//! Break timer state machine. Mirrors `BreakTimerService.swift`.
//!
//! Pure logic: every method takes the current wall-clock time in milliseconds, so it is
//! fully testable. It counts toward an absolute target time, and detects sleep/suspend as
//! a long gap between ticks (there is no portable sleep/wake notification):
//! a short sleep pushes the target forward by the time asleep, a long one starts a fresh interval.

use crate::config::{PRE_BREAK_WARNING_SECS, SLEEP_DETECTION_GAP_SECS, SLEEP_RESET_THRESHOLD_SECS};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TimerState {
    Idle,
    Running { next_break_ms: u64 },
    Paused { remaining_ms: u64 },
    OnBreak,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TimerEvent {
    PreBreakWarning,
    BreakDue,
}

#[derive(Debug, Clone)]
pub struct BreakTimer {
    state: TimerState,
    total_interval_ms: u64,
    warned_this_cycle: bool,
    last_tick_ms: u64,
}

impl BreakTimer {
    pub fn new() -> Self {
        Self { state: TimerState::Idle, total_interval_ms: 0, warned_this_cycle: false, last_tick_ms: 0 }
    }

    pub fn state(&self) -> TimerState {
        self.state
    }

    pub fn start(&mut self, now_ms: u64, interval_ms: u64) {
        self.total_interval_ms = interval_ms;
        self.warned_this_cycle = false;
        self.state = TimerState::Running { next_break_ms: now_ms + interval_ms };
        self.last_tick_ms = now_ms;
    }

    pub fn restart(&mut self, now_ms: u64) {
        self.start(now_ms, self.total_interval_ms);
    }

    pub fn pause(&mut self, now_ms: u64) {
        if let TimerState::Running { next_break_ms } = self.state {
            self.state = TimerState::Paused { remaining_ms: next_break_ms.saturating_sub(now_ms) };
        }
    }

    pub fn resume(&mut self, now_ms: u64) {
        if let TimerState::Paused { remaining_ms } = self.state {
            self.state = TimerState::Running { next_break_ms: now_ms + remaining_ms };
            self.last_tick_ms = now_ms;
        }
    }

    pub fn break_started(&mut self) {
        self.state = TimerState::OnBreak;
    }

    /// Runs a short countdown (snooze) without changing the regular work interval.
    pub fn snooze(&mut self, now_ms: u64, duration_ms: u64) {
        let regular_interval = self.total_interval_ms;
        self.start(now_ms, duration_ms);
        self.total_interval_ms = regular_interval;
        // The user just chose a snooze inside the warning window; don't warn again.
        self.warned_this_cycle = true;
    }

    pub fn remaining_ms(&self, now_ms: u64) -> u64 {
        match self.state {
            TimerState::Running { next_break_ms } => next_break_ms.saturating_sub(now_ms),
            TimerState::Paused { remaining_ms } => remaining_ms,
            TimerState::Idle | TimerState::OnBreak => 0,
        }
    }

    /// Call about once a second.
    pub fn tick(&mut self, now_ms: u64) -> Option<TimerEvent> {
        let gap_ms = now_ms.saturating_sub(self.last_tick_ms);
        self.last_tick_ms = now_ms;

        let TimerState::Running { next_break_ms } = self.state else { return None };

        if gap_ms > SLEEP_DETECTION_GAP_SECS * 1000 {
            if gap_ms >= SLEEP_RESET_THRESHOLD_SECS * 1000 {
                self.restart(now_ms);
            } else {
                self.state = TimerState::Running { next_break_ms: next_break_ms + gap_ms };
            }
            return None;
        }

        let remaining_ms = next_break_ms.saturating_sub(now_ms);
        let warning_ms = PRE_BREAK_WARNING_SECS * 1000;
        if remaining_ms == 0 {
            self.state = TimerState::OnBreak;
            Some(TimerEvent::BreakDue)
        } else if !self.warned_this_cycle && remaining_ms <= warning_ms && self.total_interval_ms > warning_ms {
            self.warned_this_cycle = true;
            Some(TimerEvent::PreBreakWarning)
        } else {
            None
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const MIN: u64 = 60_000;

    /// Ticks once a second from `from` to `to` (inclusive), collecting events.
    fn run(timer: &mut BreakTimer, from: u64, to: u64) -> Vec<(u64, TimerEvent)> {
        (from..=to).step_by(1000).filter_map(|t| timer.tick(t).map(|e| (t, e))).collect()
    }

    #[test]
    fn warns_five_minutes_before_then_triggers() {
        let mut timer = BreakTimer::new();
        timer.start(0, 25 * MIN);
        let events = run(&mut timer, 1000, 25 * MIN);
        assert_eq!(events, vec![(20 * MIN, TimerEvent::PreBreakWarning), (25 * MIN, TimerEvent::BreakDue)]);
        assert_eq!(timer.state(), TimerState::OnBreak);
    }

    #[test]
    fn no_warning_when_interval_is_not_longer_than_the_warning() {
        let mut timer = BreakTimer::new();
        timer.start(0, 5 * MIN);
        let events = run(&mut timer, 1000, 5 * MIN);
        assert_eq!(events, vec![(5 * MIN, TimerEvent::BreakDue)]);
    }

    #[test]
    fn pause_freezes_the_remaining_time() {
        let mut timer = BreakTimer::new();
        timer.start(0, 25 * MIN);
        timer.pause(10 * MIN);
        assert_eq!(timer.remaining_ms(60 * MIN), 15 * MIN);
        assert_eq!(timer.tick(60 * MIN), None);
        timer.resume(60 * MIN);
        assert_eq!(timer.remaining_ms(61 * MIN), 14 * MIN);
    }

    #[test]
    fn snooze_keeps_the_regular_interval_and_skips_the_warning() {
        let mut timer = BreakTimer::new();
        timer.start(0, 25 * MIN);
        timer.break_started();
        timer.snooze(30 * MIN, 5 * MIN);
        let events = run(&mut timer, 30 * MIN + 1000, 35 * MIN);
        assert_eq!(events, vec![(35 * MIN, TimerEvent::BreakDue)]);
        timer.restart(36 * MIN);
        assert_eq!(timer.remaining_ms(36 * MIN), 25 * MIN);
    }

    #[test]
    fn short_sleep_pushes_the_break_back() {
        let mut timer = BreakTimer::new();
        timer.start(0, 25 * MIN);
        run(&mut timer, 1000, 10 * MIN);
        // Asleep for 2 minutes: no tick in between.
        assert_eq!(timer.tick(12 * MIN), None);
        assert_eq!(timer.remaining_ms(12 * MIN), 15 * MIN);
    }

    #[test]
    fn long_sleep_starts_a_fresh_interval() {
        let mut timer = BreakTimer::new();
        timer.start(0, 25 * MIN);
        run(&mut timer, 1000, 10 * MIN);
        // Asleep for an hour, well past the break time: no break fires on wake.
        assert_eq!(timer.tick(70 * MIN), None);
        assert_eq!(timer.remaining_ms(70 * MIN), 25 * MIN);
    }
}
