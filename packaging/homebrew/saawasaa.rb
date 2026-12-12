# Homebrew cask for the Ofoq-dev/homebrew-tap repository (Casks/saawasaa.rb).
# Install: brew install --cask ofoq-dev/tap/saawasaa
#
# The app is not notarized yet, so the official homebrew/cask repository won't accept it;
# postflight clears the quarantine flag so Gatekeeper doesn't block the first launch.
cask "saawasaa" do
  version :latest
  sha256 :no_check

  url "https://github.com/Ofoq-dev/SaaWaSaa/releases/latest/download/SaaWaSaa.dmg"
  name "SaaWaSaa"
  name "ساعة وساعة"
  desc "Break reminder with Quran verses, hadiths and dhikr"
  homepage "https://github.com/Ofoq-dev/SaaWaSaa"

  depends_on macos: ">= :ventura"

  app "SaaWaSaa.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/SaaWaSaa.app"]
  end

  uninstall quit: "com.ofoq-dev.saawasaa"

  zap trash: "~/Library/Preferences/com.ofoq-dev.saawasaa.plist"
end
