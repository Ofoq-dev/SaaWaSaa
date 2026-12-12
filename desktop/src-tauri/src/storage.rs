//! Persists settings and the message deck to `state.json` in the app data directory.

use std::fs;
use std::path::{Path, PathBuf};

use serde::{Deserialize, Serialize};

use crate::config::BreakConfiguration;
use crate::messages::MessageDeck;

#[derive(Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct SavedState {
    pub config: BreakConfiguration,
    pub deck: Option<MessageDeck>,
}

pub struct Storage {
    path: PathBuf,
}

impl Storage {
    pub fn new(dir: &Path) -> Self {
        Self { path: dir.join("state.json") }
    }

    /// Missing or unreadable state falls back to defaults rather than failing to launch.
    pub fn load(&self) -> SavedState {
        fs::read_to_string(&self.path)
            .ok()
            .and_then(|json| serde_json::from_str(&json).ok())
            .unwrap_or_default()
    }

    /// Writes to a temporary file first so a crash mid-write never leaves corrupt state.
    pub fn save(&self, config: &BreakConfiguration, deck: &MessageDeck) {
        let state = SavedStateRef { config, deck };
        let result = (|| -> std::io::Result<()> {
            if let Some(dir) = self.path.parent() {
                fs::create_dir_all(dir)?;
            }
            let tmp = self.path.with_extension("json.tmp");
            fs::write(&tmp, serde_json::to_vec_pretty(&state)?)?;
            fs::rename(&tmp, &self.path)
        })();
        if let Err(error) = result {
            eprintln!("SaaWaSaa: failed to save state: {error}");
        }
    }
}

#[derive(Serialize)]
struct SavedStateRef<'a> {
    config: &'a BreakConfiguration,
    deck: &'a MessageDeck,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn round_trips_and_tolerates_a_missing_file() {
        let dir = std::env::temp_dir().join(format!("saawasaa-test-{}", std::process::id()));
        let storage = Storage::new(&dir);
        let _ = fs::remove_dir_all(&dir);
        assert_eq!(storage.load().config, BreakConfiguration::default());

        let config = BreakConfiguration { break_interval_minutes: 45, ..Default::default() };
        let deck = MessageDeck::restore(None);
        storage.save(&config, &deck);
        let loaded = storage.load();
        assert_eq!(loaded.config, config);
        assert_eq!(loaded.deck, Some(deck));
        fs::remove_dir_all(&dir).unwrap();
    }
}
