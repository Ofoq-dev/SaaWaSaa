//! Update notice (mirrors `UpdateCheckService.swift`): reads the public "latest release"
//! endpoint on GitHub at launch and every 6 hours. Sends nothing about the user.

use std::time::Duration;

use serde::Deserialize;

pub const RELEASES_PAGE_URL: &str = "https://github.com/Ofoq-dev/SaaWaSaa/releases/latest";
const LATEST_RELEASE_API: &str = "https://api.github.com/repos/Ofoq-dev/SaaWaSaa/releases/latest";
pub const CHECK_INTERVAL: Duration = Duration::from_secs(6 * 60 * 60);

#[derive(Deserialize)]
struct Release {
    tag_name: String,
    #[serde(default)]
    draft: bool,
    #[serde(default)]
    prerelease: bool,
}

/// The newer version on GitHub (e.g. "2.1.0"), or None when up to date or offline.
pub fn newer_version(current: &str) -> Option<String> {
    let release: Release = ureq::get(LATEST_RELEASE_API)
        .timeout(Duration::from_secs(20))
        .set("Accept", "application/vnd.github+json")
        .set("User-Agent", "SaaWaSaa")
        .call()
        .ok()?
        .into_json()
        .ok()?;
    if release.draft || release.prerelease {
        return None;
    }
    let remote = normalized(&release.tag_name);
    is_newer(remote, current).then(|| remote.to_string())
}

fn normalized(tag: &str) -> &str {
    tag.strip_prefix(['v', 'V']).unwrap_or(tag)
}

fn components(version: &str) -> Vec<u64> {
    normalized(version)
        .split('.')
        .map(|part| {
            let digits: String = part.chars().take_while(char::is_ascii_digit).collect();
            digits.parse().unwrap_or(0)
        })
        .collect()
}

/// Numeric dot-separated comparison: "1.10.0" > "1.9.0", "2.0" == "2.0.0".
pub fn is_newer(candidate: &str, current: &str) -> bool {
    let (lhs, rhs) = (components(candidate), components(current));
    for index in 0..lhs.len().max(rhs.len()) {
        let a = lhs.get(index).copied().unwrap_or(0);
        let b = rhs.get(index).copied().unwrap_or(0);
        if a != b {
            return a > b;
        }
    }
    false
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn compares_versions_numerically() {
        assert!(is_newer("v2.1.0", "2.0.0"));
        assert!(is_newer("1.10.0", "1.9.0"));
        assert!(is_newer("3", "2.9.9"));
        assert!(!is_newer("2.0", "2.0.0"));
        assert!(!is_newer("v1.9.0", "2.0.0"));
        assert!(!is_newer("2.0.0", "2.0.0"));
    }

    /// Hits the real GitHub API: `cargo test -- --ignored`.
    #[test]
    #[ignore]
    fn reads_the_latest_release_from_github() {
        assert!(newer_version("0.0.1").is_some());
        assert_eq!(newer_version("999.0.0"), None);
    }
}
