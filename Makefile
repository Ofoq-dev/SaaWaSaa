.PHONY: build run clean bundle run-bundle test messages

build:
	swift build -c release

run: build
	.build/release/SaaWaSaa

clean:
	swift package clean
	rm -rf .build
	rm -rf SaaWaSaa.app

bundle: build
	@echo "Creating SaaWaSaa.app bundle..."
	@rm -rf SaaWaSaa.app
	@mkdir -p SaaWaSaa.app/Contents/MacOS
	@cp .build/release/SaaWaSaa SaaWaSaa.app/Contents/MacOS/
	@cp Sources/SaaWaSaa/Resources/Info.plist SaaWaSaa.app/Contents/
	@mkdir -p SaaWaSaa.app/Contents/Resources
	@cp Sources/SaaWaSaa/Resources/AppIcon.icns SaaWaSaa.app/Contents/Resources/
	@codesign -s - SaaWaSaa.app
	@echo "Bundle created: SaaWaSaa.app"

run-bundle: bundle
	open SaaWaSaa.app

messages:
	swift Scripts/generate-messages.swift

test:
	@swiftc -o .build/test-runner \
		Sources/SaaWaSaa/Models/MotivationalMessage.swift \
		Sources/SaaWaSaa/Models/MotivationalMessage+Catalog.swift \
		Sources/SaaWaSaa/Utilities/Constants.swift \
		Sources/SaaWaSaa/Services/MessageService.swift \
		Sources/SaaWaSaa/Services/BreakTimerService.swift \
		Sources/SaaWaSaa/Models/BreakConfiguration.swift \
		Sources/SaaWaSaa/Services/LoginItemService.swift \
		Sources/SaaWaSaa/Services/SettingsService.swift \
		Sources/SaaWaSaa/ViewModels/SettingsViewModel.swift \
		Tests/SaaWaSaaTests/SaaWaSaaTests.swift
	@.build/test-runner
