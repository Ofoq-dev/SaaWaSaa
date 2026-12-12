//! Settings and constants. Mirrors `Constants.swift` and `BreakConfiguration.swift`.

use serde::{Deserialize, Serialize};

pub const DEFAULT_BREAK_INTERVAL_MINUTES: u32 = 25;
pub const DEFAULT_BREAK_DURATION_MINUTES: u32 = 3;
pub const AVAILABLE_INTERVALS: [u32; 7] = [15, 25, 30, 45, 60, 90, 120];
pub const AVAILABLE_DURATIONS: [u32; 7] = [1, 2, 3, 5, 10, 15, 30];

pub const SNOOZE_DURATION_SECS: u64 = 5 * 60;
pub const PRE_BREAK_WARNING_SECS: u64 = 5 * 60;
/// A sleep at least this long starts a fresh work interval on wake.
pub const SLEEP_RESET_THRESHOLD_SECS: u64 = 5 * 60;
/// A gap between timer ticks longer than this is treated as the machine having slept.
pub const SLEEP_DETECTION_GAP_SECS: u64 = 15;

pub const OVERLAY_FADE_OUT_MS: u64 = 600;

/// Colour scheme of the break overlay. Mirrors `OverlayTheme.swift`; the colours
/// themselves live in `ui/overlay.css` (`body[data-theme]`).
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase", from = "String")]
pub enum OverlayTheme {
    #[default]
    Charcoal,
    Navy,
    Forest,
    Teal,
    Plum,
}

impl From<String> for OverlayTheme {
    /// An unknown value (e.g. from a newer version) falls back to the default.
    fn from(value: String) -> Self {
        match value.as_str() {
            "navy" => Self::Navy,
            "forest" => Self::Forest,
            "teal" => Self::Teal,
            "plum" => Self::Plum,
            _ => Self::Charcoal,
        }
    }
}

impl OverlayTheme {
    /// Window colour before the page paints: the first stop of the theme's gradient.
    pub fn background_rgb(self) -> (u8, u8, u8) {
        match self {
            Self::Charcoal => (20, 18, 23),
            Self::Navy => (13, 13, 51),
            Self::Forest => (15, 26, 20),
            Self::Teal => (10, 26, 33),
            Self::Plum => (26, 18, 33),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct BreakConfiguration {
    pub break_interval_minutes: u32,
    pub break_duration_minutes: u32,
    pub allow_skip: bool,
    pub allow_snooze: bool,
    pub show_on_all_screens: bool,
    pub launch_at_login: bool,
    pub sound_enabled: bool,
    pub notification_enabled: bool,
    pub overlay_theme: OverlayTheme,
}

impl Default for BreakConfiguration {
    fn default() -> Self {
        Self {
            break_interval_minutes: DEFAULT_BREAK_INTERVAL_MINUTES,
            break_duration_minutes: DEFAULT_BREAK_DURATION_MINUTES,
            allow_skip: true,
            allow_snooze: true,
            show_on_all_screens: true,
            launch_at_login: false,
            sound_enabled: true,
            notification_enabled: true,
            overlay_theme: OverlayTheme::default(),
        }
    }
}

impl BreakConfiguration {
    pub fn break_interval_secs(&self) -> u64 {
        u64::from(self.break_interval_minutes.max(1)) * 60
    }

    pub fn break_duration_secs(&self) -> u64 {
        u64::from(self.break_duration_minutes.max(1)) * 60
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn missing_fields_fall_back_to_defaults() {
        let config: BreakConfiguration =
            serde_json::from_str(r#"{"breakIntervalMinutes": 45}"#).unwrap();
        assert_eq!(config.break_interval_minutes, 45);
        assert_eq!(config.break_duration_minutes, DEFAULT_BREAK_DURATION_MINUTES);
        assert!(config.allow_skip);
    }

    #[test]
    fn overlay_theme_is_read_and_unknown_values_fall_back() {
        let config: BreakConfiguration = serde_json::from_str(r#"{"overlayTheme": "navy"}"#).unwrap();
        assert_eq!(config.overlay_theme, OverlayTheme::Navy);
        let config: BreakConfiguration =
            serde_json::from_str(r#"{"breakIntervalMinutes": 30, "overlayTheme": "sunset"}"#).unwrap();
        assert_eq!(config.break_interval_minutes, 30);
        assert_eq!(config.overlay_theme, OverlayTheme::Charcoal);
        assert_eq!(serde_json::to_string(&OverlayTheme::Teal).unwrap(), r#""teal""#);
    }

    #[test]
    fn zero_minutes_is_clamped_to_one_minute() {
        let config = BreakConfiguration {
            break_interval_minutes: 0,
            break_duration_minutes: 0,
            ..Default::default()
        };
        assert_eq!(config.break_interval_secs(), 60);
        assert_eq!(config.break_duration_secs(), 60);
    }
}
