//! Motivational messages. The catalog is compiled in from `Shared/messages.json`,
//! the same file the macOS app is generated from. Deck logic mirrors `MessageService.swift`:
//! a shuffle bag (every message once before any repeats) with no two adjacent messages
//! sharing a category, including across deck boundaries.

use std::collections::{HashMap, HashSet};
use std::sync::OnceLock;

use rand::seq::SliceRandom;
use serde::{Deserialize, Serialize};

const CATALOG_JSON: &str = include_str!("../../../Shared/messages.json");

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Message {
    pub id: u32,
    pub category: String,
    pub emoji: String,
    pub text: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub source: Option<String>,
}

pub fn catalog() -> &'static [Message] {
    static CATALOG: OnceLock<Vec<Message>> = OnceLock::new();
    CATALOG.get_or_init(|| {
        serde_json::from_str(CATALOG_JSON).expect("Shared/messages.json must be valid")
    })
}

fn find(id: u32) -> Option<&'static Message> {
    catalog().iter().find(|m| m.id == id)
}

/// Persisted shuffle-bag state.
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct MessageDeck {
    deck: Vec<u32>,
    index: usize,
    last_category: Option<String>,
}

impl MessageDeck {
    /// Restores a saved deck, discarding it if the catalog has changed since it was saved.
    pub fn restore(saved: Option<MessageDeck>) -> MessageDeck {
        let mut deck = saved.unwrap_or_default();
        if !is_valid_deck(&deck.deck) {
            deck.deck = build_new_deck(deck.last_category.as_deref());
            deck.index = 0;
        }
        deck
    }

    pub fn next_message(&mut self) -> Message {
        if self.index >= self.deck.len() {
            self.deck = build_new_deck(self.last_category.as_deref());
            self.index = 0;
        }
        let id = self.deck[self.index];
        self.index += 1;
        let message = find(id).unwrap_or(&catalog()[0]).clone();
        self.last_category = Some(message.category.clone());
        message
    }
}

fn is_valid_deck(deck: &[u32]) -> bool {
    let catalog_ids: HashSet<u32> = catalog().iter().map(|m| m.id).collect();
    let deck_ids: HashSet<u32> = deck.iter().copied().collect();
    !deck.is_empty() && deck.len() == catalog_ids.len() && deck_ids == catalog_ids
}

fn build_new_deck(first_forbidden: Option<&str>) -> Vec<u32> {
    let mut ids: Vec<u32> = catalog().iter().map(|m| m.id).collect();
    ids.shuffle(&mut rand::thread_rng());
    fix_category_adjacency(&ids, first_forbidden)
}

/// Reorders `ids` so no two neighbours share a category (when the mix allows it),
/// always placing next a message from the largest remaining category that differs
/// from the previous one. `first_forbidden` is the category shown last in the previous deck.
fn fix_category_adjacency(ids: &[u32], first_forbidden: Option<&str>) -> Vec<u32> {
    // Keep bucket order deterministic (first appearance) so ties break the same way as the input order.
    let mut order: Vec<&str> = Vec::new();
    let mut buckets: HashMap<&str, Vec<u32>> = HashMap::new();
    for &id in ids {
        if let Some(message) = find(id) {
            let category = message.category.as_str();
            if !buckets.contains_key(category) {
                order.push(category);
            }
            buckets.entry(category).or_default().push(id);
        }
    }

    let mut result = Vec::with_capacity(ids.len());
    let mut last: Option<&str> = first_forbidden;
    while !buckets.is_empty() {
        let remaining: Vec<&str> = order.iter().copied().filter(|c| buckets.contains_key(c)).collect();
        let candidates: Vec<&str> = remaining.iter().copied().filter(|c| Some(*c) != last).collect();
        let pool = if candidates.is_empty() { &remaining } else { &candidates };
        let chosen = *pool
            .iter()
            .max_by_key(|c| buckets[*c].len())
            .expect("pool is never empty while buckets remain");

        let bucket = buckets.get_mut(chosen).expect("chosen bucket exists");
        let id = bucket.pop().expect("buckets are never left empty");
        if bucket.is_empty() {
            buckets.remove(chosen);
        }
        result.push(id);
        last = Some(chosen);
    }
    result
}

#[cfg(test)]
mod tests {
    use super::*;

    fn category_of(id: u32) -> &'static str {
        &find(id).unwrap().category
    }

    #[test]
    fn catalog_loads_with_unique_ids() {
        let ids: Vec<u32> = catalog().iter().map(|m| m.id).collect();
        let unique: HashSet<u32> = ids.iter().copied().collect();
        assert!(!ids.is_empty());
        assert_eq!(unique.len(), ids.len());
    }

    #[test]
    fn every_message_appears_once_per_cycle() {
        let mut deck = MessageDeck::restore(None);
        let seen: HashSet<u32> = (0..catalog().len()).map(|_| deck.next_message().id).collect();
        assert_eq!(seen.len(), catalog().len());
    }

    #[test]
    fn second_cycle_is_also_complete() {
        let mut deck = MessageDeck::restore(None);
        for _ in 0..catalog().len() {
            deck.next_message();
        }
        let seen: HashSet<u32> = (0..catalog().len()).map(|_| deck.next_message().id).collect();
        assert_eq!(seen.len(), catalog().len());
    }

    #[test]
    fn no_adjacent_messages_share_a_category_across_cycles() {
        let mut deck = MessageDeck::restore(None);
        let mut previous: Option<String> = None;
        for _ in 0..catalog().len() * 3 {
            let message = deck.next_message();
            assert_ne!(previous.as_deref(), Some(message.category.as_str()));
            previous = Some(message.category);
        }
    }

    #[test]
    fn deck_survives_a_save_and_restore() {
        let mut deck = MessageDeck::restore(None);
        let first: Vec<u32> = (0..10).map(|_| deck.next_message().id).collect();
        let json = serde_json::to_string(&deck).unwrap();
        let mut restored = MessageDeck::restore(Some(serde_json::from_str(&json).unwrap()));
        let mut seen: HashSet<u32> = first.into_iter().collect();
        for _ in 10..catalog().len() {
            seen.insert(restored.next_message().id);
        }
        assert_eq!(seen.len(), catalog().len());
    }

    #[test]
    fn stale_deck_is_rebuilt() {
        let stale = MessageDeck { deck: vec![0, 1, 2], index: 1, last_category: None };
        let restored = MessageDeck::restore(Some(stale));
        assert_eq!(restored.deck.len(), catalog().len());
        assert_eq!(restored.index, 0);
    }

    #[test]
    fn adjacency_fix_respects_the_forbidden_first_category() {
        let ids: Vec<u32> = catalog().iter().map(|m| m.id).collect();
        let first = category_of(ids[0]).to_string();
        let fixed = fix_category_adjacency(&ids, Some(&first));
        assert_ne!(category_of(fixed[0]), first);
        assert_eq!(fixed.len(), ids.len());
    }
}
