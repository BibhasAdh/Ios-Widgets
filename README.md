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

## Getting the app on your iPhone (personal use)

1. Every push to `main` runs **Build IPA** (`.github/workflows/ipa.yml`). You can also start it from Actions → Build IPA → Run workflow. When it finishes, download the **WidgetStudio-ipa** artifact. It downloads as a zip: unzip it to get `WidgetStudio.ipa`.
2. Install [Sideloadly](https://sideloadly.io) on your PC, along with the Apple Devices app or iTunes from Microsoft (for the USB drivers).
3. Plug in your iPhone, drag `WidgetStudio.ipa` into Sideloadly, sign in with the Apple ID of your paid developer account, and click **Start**.
4. On the iPhone, turn on Developer Mode if asked (Settings → Privacy & Security). Then trust your profile under Settings → General → VPN & Device Management.

Because your developer account is paid, the install lasts a year instead of 7 days.

**If themes or photos don't show up in the widgets**, the re-signing probably renamed the App Group. Use the fully signed route below instead.

## Signed builds (optional: fully signed Ad Hoc IPA)

You only need this if the sideloading route above breaks the App Group. `.github/workflows/release.yml` builds an IPA signed with your Apple Developer account. You do the setup once, all from Windows, at [developer.apple.com/account/resources](https://developer.apple.com/account/resources). The scripts are in `scripts/signing/`.

**1. Register your iPhone**
- Get its UDID: connect it to the PC, open the Apple Devices app (or iTunes), and click the serial number until the UDID shows.
- Go to **Devices → +** and add it.

**2. Create the App Group**
- Go to **Identifiers → + → App Groups**.
- Use the ID `group.com.widgetstudio.shared`.

**3. Create two App IDs**
- Go to **Identifiers → + → App IDs → App**.
- Create `com.widgetstudio.app` (the app) and `com.widgetstudio.app.widgets` (the widgets).
- On each one, tick **App Groups**, then click **Configure** and select the group from step 2.
- If Apple says a bundle ID is already taken, pick your own prefix. Then replace `com.widgetstudio.app` everywhere: `project.yml`, `release.yml`, `scripts/signing/3-Profile-ToBase64.ps1`, and the App Group string in `Shared/Support/AppGroup.swift`.

**4. Make the distribution certificate.** In PowerShell, from `scripts\signing`:
   ```powershell
   .\1-New-CertificateRequest.ps1 -Email you@example.com
   ```
   - Upload `out\WidgetStudio.csr` at **Certificates → + → Apple Distribution**, and download the `.cer`.
   - Run `.\2-Export-P12.ps1 -CerPath "$HOME\Downloads\distribution.cer"`. It asks for a password and copies the `.p12` as base64.

**5. Create two Ad Hoc provisioning profiles**
- Go to **Profiles → + → Ad Hoc**.
- Make one for `com.widgetstudio.app` and one for `com.widgetstudio.app.widgets`. For each, select your certificate and your iPhone.
- Download both. For each one, run `.\3-Profile-ToBase64.ps1 -Path <file>.mobileprovision`. It tells you which secret it belongs in.

**6. Add the GitHub repository secrets** (Settings → Secrets and variables → Actions):

   | Secret | Value |
   |---|---|
   | `BUILD_CERTIFICATE_BASE64` | base64 of the `.p12` (step 4) |
   | `P12_PASSWORD` | the password you chose in step 4 |
   | `APP_PROFILE_BASE64` | base64 of the app's profile |
   | `WIDGET_PROFILE_BASE64` | base64 of the widgets' profile |

**7. Build**
- Go to **Actions → Release (signed Ad Hoc IPA) → Run workflow**, or push a tag such as `v1.0`.
- Download the **WidgetStudio-adhoc-ipa** artifact.

**8. Install the IPA on your iPhone.** Use any of these:
- an IPA install service such as Diawi (upload the IPA, open the link on the iPhone)
- a Windows tool like 3uTools
- `ideviceinstaller -i WidgetStudio.ipa` from libimobiledevice

The workflow runs a few checks:
- It confirms each profile matches its bundle ID.
- It warns if the profiles lack the App Group.
- It deletes the temporary keychain afterwards.

`scripts/signing/out/` holds your private key and is in `.gitignore`. Never commit it.

**Adding another iPhone:** register it, then edit both profiles to include it. Download them again and update the two profile secrets.

**Profiles expire after a year.** When they do, regenerate them the same way.

## Known limits

These come from iOS:
- Widgets can't animate continuously, so there's no ticking second hand. Clocks update every minute.
- Widgets refresh on a system budget: battery about every 15 minutes, weather about every 30.
- Photos are downscaled to 1000 px to stay under the widget memory cap.
