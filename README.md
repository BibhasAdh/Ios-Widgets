# Widget Studio

An iOS 17+ app with lots of good-looking Home Screen and Lock Screen widgets, plus a theme editor. You make a theme once and pick it on any widget.

## Widgets

| Widget | Sizes | Options (Edit Widget) |
|---|---|---|
| Digital Clock | S · M · L · Lock Screen | theme, show date |
| Analog Clock | S · M · L · Lock Screen | theme, show numbers |
| Calendar | S · M · L · Lock Screen | theme |
| Countdown | S · M · Lock Screen | event, date, emoji, theme |
| Photo Frame | S · M · L | change interval, caption, show date, theme |
| Quote of the Day | S · M · L | source (all / built-in / mine), theme · tap ➜ for the next quote |
| Note | S · M · L | title, text, theme |
| Word | S · M | text / emoji, theme |
| Weather | S · M · L | theme (data from Open-Meteo, no API key) |
| Battery | S · M · Lock Screen | theme |
| Moon Phase | S · M · L · Lock Screen | theme |
| Aesthetic | S · M · L | style (blobs / rings / waves / plain), caption, theme |

The app has four tabs:
- **Widgets:** a gallery of every widget in every size. Tap a theme chip to preview it.
- **Themes:** 14 presets. Duplicate one, or tap **+** to build your own: background (solid, gradients or your own photo), colors, font, weight and pattern, with a live preview.
- **Content:** photos for the Photo Frame widget and your own quotes.
- **Settings:** 24-hour time, °C/°F, location and a fallback city.

## Project layout

```
project.yml          XcodeGen spec (the .xcodeproj is generated, never committed)
Shared/              Code used by both the app and the widget extension
  Theme/             Theme model, presets, store, background and pattern drawing
  Data/              Photo, quote and weather storage
  Intents/           ThemeEntity (theme picker) and the option enums
  WidgetViews/       The SwiftUI view for every widget, also used by the in-app gallery
WidgetsExtension/    Timeline providers and widget definitions
App/                 The app: gallery, theme editor, content, settings
Tests/               Unit tests and UI screenshot tests
.github/workflows/   CI on GitHub's macOS runners
```

## Building without a Mac (GitHub Actions)

1. Create an empty repository on GitHub. Then, from this folder:
   ```
   git init
   git add .
   git commit -m "Widget Studio"
   git branch -M main
   git remote add origin https://github.com/<you>/<repo>.git
   git push -u origin main
   ```
2. Open the repo's **Actions** tab. The **iOS build & test** workflow runs on every push. It:
   - generates the Xcode project with XcodeGen
   - builds the app and widget extension for the iOS Simulator
   - runs the unit tests and the UI screenshot test
3. When the run finishes, download its artifacts:
   - **screenshots:** the gallery in several themes, plus the editor, content and settings screens. This is how you see the widgets from Windows.
   - **test-results:** the full `xcodebuild.log` and `.xcresult`, if something fails.
   - **WidgetStudio-simulator-app:** the simulator build.

## Putting it on a real iPhone

Installing on a real device needs code signing. You have two options:

- **Apple Developer Program ($99/year):** create the App IDs `com.widgetstudio.app` and `com.widgetstudio.app.widgets`, both with the App Group `group.com.widgetstudio.shared`. Put the certificate and provisioning profiles into GitHub secrets, and a release workflow can build a signed IPA or upload to TestFlight.
- **Free Apple ID + a sideloading tool** (Sideloadly or AltStore): the app has to be re-signed every 7 days. Re-signing can rename the App Group, which stops the widgets from seeing your themes and photos.

If you use your own bundle IDs, change them in `project.yml`, and change the App Group string in both `project.yml` and `Shared/Support/AppGroup.swift`.

## Known limits

These come from iOS:
- Widgets can't animate continuously, so there's no ticking second hand. Clocks update every minute.
- Widgets refresh on a system budget: battery about every 15 minutes, weather about every 30.
- Photos are downscaled to 1000 px to stay under the widget memory cap.
