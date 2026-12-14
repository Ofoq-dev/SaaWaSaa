DMG_STAGING := .build/dmg
BIN_DIR ?= .build/release

.PHONY: build run clean bundle run-bundle test messages universal assemble-app dist

build:
	swift build -c release

run: build
	.build/release/SaaWaSaa

clean:
	swift package clean
	rm -rf .build
	rm -rf SaaWaSaa.app SaaWaSaa.dmg SaaWaSaa.zip

bundle: build
	@$(MAKE) --no-print-directory assemble-app

# Universal (Apple Silicon + Intel) release build — no Xcode needed.
universal:
	swift build -c release --arch arm64 --arch x86_64

# Packs whatever binary is in .build/release into SaaWaSaa.app (ad-hoc signed).
assemble-app:
	@echo "Creating SaaWaSaa.app bundle..."
	@rm -rf SaaWaSaa.app
	@mkdir -p SaaWaSaa.app/Contents/MacOS
	@cp $(BIN_DIR)/SaaWaSaa SaaWaSaa.app/Contents/MacOS/
	@cp Sources/SaaWaSaa/Resources/Info.plist SaaWaSaa.app/Contents/
	@mkdir -p SaaWaSaa.app/Contents/Resources
	@cp Sources/SaaWaSaa/Resources/AppIcon.icns SaaWaSaa.app/Contents/Resources/
	@codesign --force -s - SaaWaSaa.app
	@echo "Bundle created: SaaWaSaa.app ($$(lipo -archs SaaWaSaa.app/Contents/MacOS/SaaWaSaa))"

# Release artifacts: universal SaaWaSaa.app packed as SaaWaSaa.dmg and SaaWaSaa.zip.
# The universal output folder differs between toolchains (.build/apple/... with Xcode,
# .build/out/... with Command Line Tools), so ask SwiftPM where it is.
dist: universal
	@$(MAKE) --no-print-directory assemble-app BIN_DIR="$$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"
	@archs="$$(lipo -archs SaaWaSaa.app/Contents/MacOS/SaaWaSaa)"; case "$$archs" in *arm64*) ;; *) echo "Not universal: $$archs"; exit 1;; esac; case "$$archs" in *x86_64*) ;; *) echo "Not universal: $$archs"; exit 1;; esac
	@rm -rf $(DMG_STAGING) SaaWaSaa.dmg SaaWaSaa.zip
	@mkdir -p $(DMG_STAGING)
	@cp -R SaaWaSaa.app $(DMG_STAGING)/
	@ln -s /Applications $(DMG_STAGING)/Applications
	@hdiutil create -quiet -volname "SaaWaSaa" -srcfolder $(DMG_STAGING) -ov -format UDZO SaaWaSaa.dmg
	@rm -rf $(DMG_STAGING)
	@ditto -c -k --keepParent SaaWaSaa.app SaaWaSaa.zip
	@echo "Created SaaWaSaa.dmg and SaaWaSaa.zip (version $$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Sources/SaaWaSaa/Resources/Info.plist))"

run-bundle: bundle
	open SaaWaSaa.app

messages:
	swift Scripts/generate-messages.swift

test:
	@mkdir -p .build
	@swiftc -o .build/test-runner \
		Sources/SaaWaSaa/Models/MotivationalMessage.swift \
		Sources/SaaWaSaa/Models/MotivationalMessage+Catalog.swift \
		Sources/SaaWaSaa/Utilities/Constants.swift \
		Sources/SaaWaSaa/Services/MessageService.swift \
		Sources/SaaWaSaa/Services/BreakTimerService.swift \
		Sources/SaaWaSaa/Models/BreakConfiguration.swift \
		Sources/SaaWaSaa/Models/OverlayTheme.swift \
		Sources/SaaWaSaa/Services/LoginItemService.swift \
		Sources/SaaWaSaa/Services/SettingsService.swift \
		Sources/SaaWaSaa/Services/UpdateCheckService.swift \
		Sources/SaaWaSaa/Services/UpdateInstaller.swift \
		Sources/SaaWaSaa/ViewModels/SettingsViewModel.swift \
		Tests/SaaWaSaaTests/SaaWaSaaTests.swift
	@.build/test-runner
