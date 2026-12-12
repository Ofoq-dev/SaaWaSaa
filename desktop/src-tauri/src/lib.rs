//! SaaWaSaa for Windows and Linux. Mirrors the macOS app's `AppDelegate` coordinator:
//! a one-second ticker drives `BreakTimer`; when a break is due, one full-screen overlay
//! window is opened per monitor; when it ends (complete, skip, or snooze) the overlays
//! fade out and the timer starts the next cycle.

mod config;
mod messages;
mod storage;
mod timer;
mod update;

use std::sync::Mutex;
use std::thread;
use std::time::{Duration, SystemTime, UNIX_EPOCH};

use serde::Serialize;
use tauri::menu::{Menu, MenuItem, PredefinedMenuItem};
use tauri::tray::TrayIconBuilder;
use tauri::window::Color;
use tauri::{AppHandle, Emitter, Manager, RunEvent, WebviewUrl, WebviewWindow, WebviewWindowBuilder, WindowEvent, Wry};
use tauri_plugin_autostart::{MacosLauncher, ManagerExt};
use tauri_plugin_notification::NotificationExt;
use tauri_plugin_opener::OpenerExt;

use config::{BreakConfiguration, OverlayTheme};
use messages::{Message, MessageDeck};
use storage::Storage;
use timer::{BreakTimer, TimerEvent, TimerState};

const APP_NAME: &str = "ساعة وساعة";
const OVERLAY_PREFIX: &str = "overlay-";
const SETTINGS_LABEL: &str = "settings";
const WEBSITE_URL: &str = "https://ofoq.dev";
/// WebView2 (Windows) arguments: wry's defaults plus autoplay, so the break chime plays without a click.
/// Every window must use the same arguments, or WebView2 refuses to create the second one.
const WEBVIEW2_ARGS: &str =
    "--disable-features=msWebOOUI,msPdfOOUI,msSmartScreenProtection --autoplay-policy=no-user-gesture-required";

fn now_ms() -> u64 {
    SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_millis() as u64).unwrap_or(0)
}

// MARK: - State

struct BreakSession {
    generation: u64,
    message: Message,
    ends_at_ms: u64,
    duration_ms: u64,
    allow_skip: bool,
    allow_snooze: bool,
    sound_enabled: bool,
    theme: OverlayTheme,
}

struct Inner {
    config: BreakConfiguration,
    deck: MessageDeck,
    timer: BreakTimer,
    /// The break on screen; `None` once it starts ending.
    session: Option<BreakSession>,
    /// True from the moment a break starts until its overlays have closed.
    /// Prevents double triggers (timer expiry racing a manual "break now").
    break_active: bool,
    generation: u64,
}

struct Core {
    inner: Mutex<Inner>,
    storage: Storage,
    tray: Mutex<Option<TrayItems>>,
}

impl Core {
    fn lock(&self) -> std::sync::MutexGuard<'_, Inner> {
        // A panic while holding the lock must not take the whole app down with it.
        self.inner.lock().unwrap_or_else(|poisoned| poisoned.into_inner())
    }

    fn save(&self, inner: &Inner) {
        self.storage.save(&inner.config, &inner.deck);
    }
}

fn core_of(app: &AppHandle) -> tauri::State<'_, Core> {
    app.state::<Core>()
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum BreakEnd {
    Complete,
    Skip,
    Snooze,
}

// MARK: - Break lifecycle

fn trigger_break(app: &AppHandle) {
    let core = core_of(app);
    let (generation, show_on_all_screens, theme) = {
        let mut inner = core.lock();
        if inner.break_active {
            return;
        }
        inner.break_active = true;
        inner.generation += 1;
        inner.timer.break_started();

        let message = inner.deck.next_message();
        core.save(&inner);

        let duration_ms = inner.config.break_duration_secs() * 1000;
        inner.session = Some(BreakSession {
            generation: inner.generation,
            message,
            ends_at_ms: now_ms() + duration_ms,
            duration_ms,
            allow_skip: inner.config.allow_skip,
            allow_snooze: inner.config.allow_snooze,
            sound_enabled: inner.config.sound_enabled,
            theme: inner.config.overlay_theme,
        });
        (inner.generation, inner.config.show_on_all_screens, inner.config.overlay_theme)
    };
    refresh_tray(app);
    open_overlays(app, generation, show_on_all_screens, theme);
}

fn open_overlays(app: &AppHandle, generation: u64, show_on_all_screens: bool, theme: OverlayTheme) {
    // Window colour before the page paints, so the fade-in starts from the theme's colour.
    let (red, green, blue) = theme.background_rgb();
    let background = Color(red, green, blue, 255);
    let primary = app.primary_monitor().ok().flatten();
    let monitors = if show_on_all_screens {
        app.available_monitors().unwrap_or_default()
    } else {
        primary.clone().into_iter().collect()
    };
    let monitors = if monitors.is_empty() { primary.into_iter().collect() } else { monitors };

    for (index, monitor) in monitors.iter().enumerate() {
        let label = format!("{OVERLAY_PREFIX}{generation}-{index}");
        let window = WebviewWindowBuilder::new(app, &label, WebviewUrl::App("overlay.html".into()))
            .title(APP_NAME)
            .decorations(false)
            .always_on_top(true)
            .skip_taskbar(true)
            .resizable(false)
            .visible(false)
            .visible_on_all_workspaces(true)
            .background_color(background)
            .additional_browser_args(WEBVIEW2_ARGS)
            .build();
        let window = match window {
            Ok(window) => window,
            Err(error) => {
                eprintln!("SaaWaSaa: failed to open overlay {label}: {error}");
                continue;
            }
        };
        let _ = window.set_position(*monitor.position());
        let _ = window.set_size(*monitor.size());
        // Fullscreen covers taskbars and panels on Windows and Linux. On macOS (development
        // only) it would open a separate Space, so the sized always-on-top window is used.
        #[cfg(not(target_os = "macos"))]
        let _ = window.set_fullscreen(true);
        let _ = window.show();
        if index == 0 {
            let _ = window.set_focus();
        }
    }
}

fn end_break(app: &AppHandle, kind: BreakEnd) {
    let core = core_of(app);
    let (generation, play_end_sound) = {
        let mut inner = core.lock();
        let Some(session) = inner.session.take() else { return };
        let allowed = match kind {
            BreakEnd::Complete => true,
            BreakEnd::Skip => session.allow_skip,
            // Snooze is also the emergency exit, which is always available.
            BreakEnd::Snooze => true,
        };
        if !allowed {
            inner.session = Some(session);
            return;
        }
        (session.generation, session.sound_enabled && kind != BreakEnd::Snooze)
    };

    let prefix = format!("{OVERLAY_PREFIX}{generation}-");
    let overlays: Vec<WebviewWindow> = app
        .webview_windows()
        .into_iter()
        .filter(|(label, _)| label.starts_with(&prefix))
        .map(|(_, window)| window)
        .collect();
    // Only this break's overlays are open (break_active blocks a new one until they close).
    let _ = app.emit("break-ending", serde_json::json!({ "playSound": play_end_sound }));

    let app = app.clone();
    thread::spawn(move || {
        thread::sleep(Duration::from_millis(config::OVERLAY_FADE_OUT_MS));
        for window in overlays {
            let _ = window.destroy();
        }
        let core = core_of(&app);
        {
            let mut inner = core.lock();
            let now = now_ms();
            match kind {
                BreakEnd::Snooze => inner.timer.snooze(now, config::SNOOZE_DURATION_SECS * 1000),
                BreakEnd::Complete | BreakEnd::Skip => {
                    let interval = inner.config.break_interval_secs() * 1000;
                    inner.timer.start(now, interval);
                }
            }
            inner.break_active = false;
        }
        refresh_tray(&app);
    });
}

fn show_pre_break_warning(app: &AppHandle) {
    let minutes = config::PRE_BREAK_WARNING_SECS / 60;
    let result = app
        .notification()
        .builder()
        .title(APP_NAME)
        .body(format!("الاستراحة بعد {}", arabic_minutes(minutes)))
        .show();
    if let Err(error) = result {
        eprintln!("SaaWaSaa: failed to show notification: {error}");
    }
}

fn start_ticker(app: AppHandle) {
    thread::spawn(move || loop {
        thread::sleep(Duration::from_secs(1));
        let now = now_ms();
        let (event, break_over, notify) = {
            let core = core_of(&app);
            let mut inner = core.lock();
            let event = inner.timer.tick(now);
            let break_over = inner.session.as_ref().is_some_and(|s| now >= s.ends_at_ms);
            (event, break_over, inner.config.notification_enabled)
        };
        match event {
            Some(TimerEvent::BreakDue) => trigger_break(&app),
            Some(TimerEvent::PreBreakWarning) if notify => show_pre_break_warning(&app),
            _ => {}
        }
        if break_over {
            end_break(&app, BreakEnd::Complete);
        }
        refresh_tray(&app);
    });
}

// MARK: - Tray

struct TrayItems {
    menu: Menu<Wry>,
    status: MenuItem<Wry>,
    /// "تحديث متوفر", inserted before Settings once a newer release is found.
    update: Option<MenuItem<Wry>>,
    pause: MenuItem<Wry>,
    restart: MenuItem<Wry>,
    last_status: String,
    last_pause: String,
}

/// Arabic count of minutes with the correct noun form.
fn arabic_minutes(minutes: u64) -> String {
    match minutes {
        1 => "دقيقة واحدة".to_string(),
        2 => "دقيقتين".to_string(),
        3..=10 => format!("{minutes} دقائق"),
        _ => format!("{minutes} دقيقة"),
    }
}

fn status_text(state: TimerState, remaining_ms: u64) -> String {
    let minutes = remaining_ms.div_ceil(60_000);
    let remaining = if remaining_ms < 60_000 { "أقل من دقيقة".to_string() } else { arabic_minutes(minutes) };
    match state {
        TimerState::Running { .. } => format!("الاستراحة القادمة بعد {remaining}"),
        TimerState::Paused { .. } => format!("متوقف مؤقتاً — متبقٍ {remaining}"),
        TimerState::OnBreak => "وقت الاستراحة".to_string(),
        TimerState::Idle => APP_NAME.to_string(),
    }
}

fn setup_tray(app: &AppHandle) -> tauri::Result<()> {
    let status = MenuItem::with_id(app, "status", APP_NAME, false, None::<&str>)?;
    let pause = MenuItem::with_id(app, "pause", "إيقاف مؤقت", true, None::<&str>)?;
    let restart = MenuItem::with_id(app, "restart", "بدء من جديد", true, None::<&str>)?;
    let break_now = MenuItem::with_id(app, "break_now", "استراحة الآن", true, None::<&str>)?;
    let settings = MenuItem::with_id(app, "settings", "الإعدادات", true, None::<&str>)?;
    let quit = MenuItem::with_id(app, "quit", "إنهاء", true, None::<&str>)?;
    let menu = Menu::with_items(
        app,
        &[
            &status,
            &PredefinedMenuItem::separator(app)?,
            &pause,
            &restart,
            &break_now,
            &PredefinedMenuItem::separator(app)?,
            &settings,
            &quit,
        ],
    )?;

    let mut builder = TrayIconBuilder::with_id("main")
        .menu(&menu)
        .show_menu_on_left_click(true)
        .tooltip(APP_NAME)
        .on_menu_event(|app, event| {
            let app = app.clone();
            let id = event.id.as_ref().to_string();
            // Run off the event-loop thread: some actions open windows.
            thread::spawn(move || handle_menu(&app, &id));
        });
    if let Some(icon) = app.default_window_icon() {
        builder = builder.icon(icon.clone());
    }
    builder.build(app)?;

    *core_of(app).tray.lock().unwrap_or_else(|p| p.into_inner()) = Some(TrayItems {
        menu,
        status,
        update: None,
        pause,
        restart,
        last_status: String::new(),
        last_pause: String::new(),
    });
    refresh_tray(app);
    Ok(())
}

fn handle_menu(app: &AppHandle, id: &str) {
    match id {
        "pause" => {
            {
                let core = core_of(app);
                let mut inner = core.lock();
                let now = now_ms();
                match inner.timer.state() {
                    TimerState::Running { .. } => inner.timer.pause(now),
                    TimerState::Paused { .. } => inner.timer.resume(now),
                    _ => {}
                }
            }
            refresh_tray(app);
        }
        "restart" => {
            {
                let core = core_of(app);
                let mut inner = core.lock();
                if matches!(inner.timer.state(), TimerState::Running { .. } | TimerState::Paused { .. }) {
                    inner.timer.restart(now_ms());
                }
            }
            refresh_tray(app);
        }
        "break_now" => trigger_break(app),
        "settings" => open_settings(app),
        "update" => {
            let _ = app.opener().open_url(update::RELEASES_PAGE_URL, None::<&str>);
        }
        "quit" => app.exit(0),
        _ => {}
    }
}

/// Updates the tray menu; only touches items whose text changed (Linux re-exports the whole menu on each change).
fn refresh_tray(app: &AppHandle) {
    let core = core_of(app);
    let (state, remaining_ms) = {
        let inner = core.lock();
        (inner.timer.state(), inner.timer.remaining_ms(now_ms()))
    };
    let mut tray = core.tray.lock().unwrap_or_else(|p| p.into_inner());
    let Some(items) = tray.as_mut() else { return };

    let status = status_text(state, remaining_ms);
    if status != items.last_status {
        let _ = items.status.set_text(&status);
        if let Some(icon) = app.tray_by_id("main") {
            let _ = icon.set_tooltip(Some(format!("{APP_NAME} — {status}")));
        }
        items.last_status = status;
    }

    let paused = matches!(state, TimerState::Paused { .. });
    let counting = matches!(state, TimerState::Running { .. }) || paused;
    let pause_text = if paused { "استئناف" } else { "إيقاف مؤقت" };
    if pause_text != items.last_pause {
        let _ = items.pause.set_text(pause_text);
        items.last_pause = pause_text.to_string();
    }
    let _ = items.pause.set_enabled(counting);
    let _ = items.restart.set_enabled(counting);
}

// MARK: - Update notice

/// Position of the Settings item in the tray menu; the update item goes just before it (as on the Mac).
const SETTINGS_MENU_POSITION: usize = 6;

fn start_update_checks(app: AppHandle) {
    let current = app.package_info().version.to_string();
    thread::spawn(move || loop {
        if let Some(version) = update::newer_version(&current) {
            show_update_available(&app, &version);
        }
        thread::sleep(update::CHECK_INTERVAL);
    });
}

fn show_update_available(app: &AppHandle, version: &str) {
    let text = format!("تحديث متوفر ({version})");
    let core = core_of(app);
    let mut tray = core.tray.lock().unwrap_or_else(|p| p.into_inner());
    let Some(items) = tray.as_mut() else { return };
    if let Some(item) = &items.update {
        let _ = item.set_text(&text);
        return;
    }
    let Ok(item) = MenuItem::with_id(app, "update", &text, true, None::<&str>) else { return };
    if items.menu.insert(&item, SETTINGS_MENU_POSITION).is_ok() {
        items.update = Some(item);
    }
}

// MARK: - Settings window

fn open_settings(app: &AppHandle) {
    if let Some(window) = app.get_webview_window(SETTINGS_LABEL) {
        let _ = window.unminimize();
        let _ = window.show();
        let _ = window.set_focus();
        return;
    }
    let result = WebviewWindowBuilder::new(app, SETTINGS_LABEL, WebviewUrl::App("settings.html".into()))
        .title(format!("{APP_NAME} — الإعدادات"))
        .inner_size(420.0, 700.0)
        .resizable(false)
        .maximizable(false)
        .minimizable(false)
        .center()
        .focused(true)
        .additional_browser_args(WEBVIEW2_ARGS)
        .build();
    if let Err(error) = result {
        eprintln!("SaaWaSaa: failed to open settings: {error}");
    }
}

// MARK: - Commands

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct BreakInfo {
    message: Message,
    ends_at_ms: u64,
    duration_ms: u64,
    allow_skip: bool,
    allow_snooze: bool,
    /// Only the overlay on the first screen plays sounds.
    play_sound: bool,
    snooze_minutes: u64,
    theme: OverlayTheme,
}

#[tauri::command]
fn get_break_info(window: WebviewWindow, core: tauri::State<'_, Core>) -> Option<BreakInfo> {
    let inner = core.lock();
    let session = inner.session.as_ref()?;
    let is_primary = window.label().ends_with("-0");
    Some(BreakInfo {
        message: session.message.clone(),
        ends_at_ms: session.ends_at_ms,
        duration_ms: session.duration_ms,
        allow_skip: session.allow_skip,
        allow_snooze: session.allow_snooze,
        play_sound: is_primary && session.sound_enabled,
        snooze_minutes: config::SNOOZE_DURATION_SECS / 60,
        theme: session.theme,
    })
}

#[tauri::command]
fn skip_break(app: AppHandle) {
    thread::spawn(move || end_break(&app, BreakEnd::Skip));
}

#[tauri::command]
fn snooze_break(app: AppHandle) {
    thread::spawn(move || end_break(&app, BreakEnd::Snooze));
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct SettingsInfo {
    config: BreakConfiguration,
    intervals: Vec<u32>,
    durations: Vec<u32>,
    snooze_minutes: u64,
    warning_minutes: u64,
    version: String,
}

#[tauri::command]
fn get_settings(app: AppHandle, core: tauri::State<'_, Core>) -> SettingsInfo {
    // Launch at login can be changed outside the app; the system is the source of truth.
    let system_autostart = app.autolaunch().is_enabled().ok();
    let mut inner = core.lock();
    if let Some(enabled) = system_autostart {
        if inner.config.launch_at_login != enabled {
            inner.config.launch_at_login = enabled;
            core.save(&inner);
        }
    }
    SettingsInfo {
        config: inner.config.clone(),
        intervals: config::AVAILABLE_INTERVALS.to_vec(),
        durations: config::AVAILABLE_DURATIONS.to_vec(),
        snooze_minutes: config::SNOOZE_DURATION_SECS / 60,
        warning_minutes: config::PRE_BREAK_WARNING_SECS / 60,
        version: app.package_info().version.to_string(),
    }
}

/// Applies new settings and returns what was actually saved
/// (launch at login reverts if the system refuses it).
#[tauri::command]
fn update_settings(app: AppHandle, core: tauri::State<'_, Core>, config: BreakConfiguration) -> BreakConfiguration {
    let mut config = config;
    let previous = core.lock().config.clone();

    if config.launch_at_login != previous.launch_at_login {
        let autolaunch = app.autolaunch();
        let result = if config.launch_at_login { autolaunch.enable() } else { autolaunch.disable() };
        if let Err(error) = result {
            eprintln!("SaaWaSaa: failed to change launch at login: {error}");
            config.launch_at_login = previous.launch_at_login;
        }
    }

    {
        let mut inner = core.lock();
        // A new work interval restarts a running countdown; paused or on-break timers pick it up next cycle.
        if config.break_interval_minutes != inner.config.break_interval_minutes
            && matches!(inner.timer.state(), TimerState::Running { .. })
        {
            inner.timer.start(now_ms(), config.break_interval_secs() * 1000);
        }
        inner.config = config.clone();
        core.save(&inner);
    }
    refresh_tray(&app);
    config
}

#[tauri::command]
fn open_website(app: AppHandle) {
    let _ = app.opener().open_url(WEBSITE_URL, None::<&str>);
}

// MARK: - Entry point

pub fn run() {
    let app = tauri::Builder::default()
        // Must be first: a second launch just brings up the settings of the running instance.
        .plugin(tauri_plugin_single_instance::init(|app, _argv, _cwd| {
            let app = app.clone();
            thread::spawn(move || open_settings(&app));
        }))
        .plugin(tauri_plugin_autostart::init(MacosLauncher::LaunchAgent, None))
        .plugin(tauri_plugin_notification::init())
        .plugin(tauri_plugin_opener::init())
        .invoke_handler(tauri::generate_handler![
            get_break_info,
            skip_break,
            snooze_break,
            get_settings,
            update_settings,
            open_website
        ])
        .on_window_event(|window, event| {
            // Overlays close only through skip, snooze, or the break ending (Alt+F4 is ignored).
            if let WindowEvent::CloseRequested { api, .. } = event {
                if window.label().starts_with(OVERLAY_PREFIX) {
                    api.prevent_close();
                }
            }
        })
        .setup(|app| {
            #[cfg(target_os = "macos")]
            app.set_activation_policy(tauri::ActivationPolicy::Accessory);

            let storage = Storage::new(&app.path().app_data_dir()?);
            let saved = storage.load();
            let mut timer = BreakTimer::new();
            timer.start(now_ms(), saved.config.break_interval_secs() * 1000);
            app.manage(Core {
                inner: Mutex::new(Inner {
                    config: saved.config,
                    deck: MessageDeck::restore(saved.deck),
                    timer,
                    session: None,
                    break_active: false,
                    generation: 0,
                }),
                storage,
                tray: Mutex::new(None),
            });

            setup_tray(app.handle())?;
            start_ticker(app.handle().clone());
            start_update_checks(app.handle().clone());
            Ok(())
        })
        .build(tauri::generate_context!())
        .expect("error while building SaaWaSaa");

    app.run(|_app, event| {
        // Keep running in the tray when the settings window closes; only "quit" (exit code set) exits.
        if let RunEvent::ExitRequested { api, code, .. } = event {
            if code.is_none() {
                api.prevent_exit();
            }
        }
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn arabic_minutes_uses_the_right_noun_form() {
        assert_eq!(arabic_minutes(1), "دقيقة واحدة");
        assert_eq!(arabic_minutes(2), "دقيقتين");
        assert_eq!(arabic_minutes(5), "5 دقائق");
        assert_eq!(arabic_minutes(25), "25 دقيقة");
    }

    #[test]
    fn status_rounds_up_to_whole_minutes() {
        let running = TimerState::Running { next_break_ms: 0 };
        assert_eq!(status_text(running, 24 * 60_000 + 1), "الاستراحة القادمة بعد 25 دقيقة");
        assert_eq!(status_text(running, 30_000), "الاستراحة القادمة بعد أقل من دقيقة");
    }
}
