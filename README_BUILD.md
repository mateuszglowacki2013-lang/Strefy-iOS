# Strefy - iOS Build Instructions

## Project Overview

This is a native iOS port of the Android "Strefy" app, built with SwiftUI. It wraps the web app at `https://strefy.lovable.app` with a beautiful animated splash screen, offline error handling, and haptic/audio feedback.

## Features (1:1 match with Android)

- **Animated Splash Screen** (7 seconds)
  - Gradient background (deep pine forest green)
  - 28 animated leaves converging in spiral motion
  - Background drifting particles (bokeh + golden pollen)
  - Pulsating green aura
  - Touch-reactive sparkles
  - "Welcome" and "STREFY" text animations
  - Synthesized bell chime audio (F# Major pentatonic)
  - Haptic feedback patterns

- **WebView** - Loads https://strefy.lovable.app
  - Full WKWebView with JavaScript enabled
  - Mixed content allowed
  - SSL certificate handling
  - Navigation gestures enabled

- **Offline Screen** - Black background with dead tree image
  - Shown when no internet connection detected
  - Uses the same tree image as the Android version

- **Network Monitoring** - Real-time connectivity detection
  - Uses NWPathMonitor (iOS native)
  - Automatic offline/online switching

## Requirements

- **macOS** with Xcode 15.0 or later
- **iOS 15.0+** deployment target
- **Swift 5.0+**
- Apple Developer Account (for device testing / App Store)

## Build Instructions

### Option 1: Build locally with Xcode

1. Unzip the `Strefy-iOS.zip` file
2. Open `Strefy.xcodeproj` in Xcode
3. Select your target device (iPhone simulator or connected device)
4. Update the Bundle Identifier if needed:
   - Select the project in the navigator
   - Go to "Signing & Capabilities" tab
   - Update `PRODUCT_BUNDLE_IDENTIFIER` (default: `com.aistudio.strefy`)
5. Press `Cmd+B` to build or `Cmd+R` to run

### Option 2: Build with xcodebuild (command line)

```bash
# Navigate to project directory
cd Strefy-iOS

# Build for simulator
xcodebuild -project Strefy.xcodeproj -scheme Strefy -destination 'platform=iOS Simulator,name=iPhone 15' build

# Build for device (requires signing)
xcodebuild -project Strefy.xcodeproj -scheme Strefy -destination 'generic/platform=iOS' build

# Archive for App Store distribution
xcodebuild -project Strefy.xcodeproj -scheme Strefy -destination 'generic/platform=iOS' archive -archivePath Strefy.xcarchive

# Export .ipa from archive
xcodebuild -exportArchive -archivePath Strefy.xcarchive -exportPath ./ipa -exportOptionsPlist ExportOptions.plist
```

### Option 3: Cloud Build Services

#### VoltBuilder
1. Go to https://volt.build/ and sign in
2. Create a new project and upload the `Strefy-iOS` folder
3. Configure signing with your Apple Developer certificate
4. Build - the .ipa will be generated automatically

#### Codemagic (recommended, includes ready `codemagic.yaml`)

This project ships with a ready-to-use `codemagic.yaml` at the repo root, so
Codemagic will detect and run it automatically.

1. **Push this project to a Git repo** (GitHub/GitLab/Bitbucket) — Codemagic
   builds from a repository, not a raw zip upload.
2. Go to https://codemagic.io/ and sign up (signing in with GitHub is
   easiest — it grants repo access immediately).
3. **Add application** → select your `strefy-ios` repository. Codemagic
   detects `codemagic.yaml` and configures the `ios-strefy` workflow.
4. **Set up code signing** (choose ONE):
   - **Automatic (recommended)**: In Codemagic → *Teams → Personal
     Account → Integrations → Apple Developer Portal*, add an
     App Store Connect API key (create it in App Store Connect →
     Users and Access → Keys → "+", download the `.p8` file, note the
     Key ID and Issuer ID). Codemagic will generate certificates and
     provisioning profiles automatically.
   - **Manual**: export a Distribution `.p12` certificate and a
     `.mobileprovision` profile from the Apple Developer Portal and
     upload them under *Code signing identities* in Codemagic.
5. Edit `codemagic.yaml` if needed:
   - `distribution_type`: `ad_hoc` (install on registered test devices)
     or `app_store` (for TestFlight/App Store)
   - `bundle_identifier`: must match `PRODUCT_BUNDLE_IDENTIFIER` in
     `project.pbxproj` (default `com.aistudio.strefy`)
   - Update the `email.recipients` field with your own email
6. Click **Start new build** and pick the `ios-strefy` workflow.
7. When the build finishes, download the `.ipa` from the **Artifacts**
   tab, or (if you enabled `app_store_connect` publishing) find it
   directly in TestFlight.

Installing the `.ipa` on a physical device:
- **Ad-hoc build**: device UDID must be registered in your Apple
  Developer account beforehand; install via TestFlight, Apple
  Configurator, or a service like Diawi.
- **App Store/TestFlight build**: install via the TestFlight app after
  Apple processes it (usually a few minutes).

#### GitHub Actions
Use this workflow file (`.github/workflows/ios.yml`):

```yaml
name: iOS Build
on: [workflow_dispatch]
jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build IPA
        run: |
          xcodebuild -project Strefy.xcodeproj -scheme Strefy -sdk iphoneos -configuration Release archive -archivePath Strefy.xcarchive CODE_SIGNING_ALLOWED=NO
```

## Project Structure

```
Strefy-iOS/
├── Strefy.xcodeproj/           # Xcode project
│   └── project.pbxproj         # Project configuration
├── Strefy/                     # Source code
│   ├── StrefyApp.swift         # App entry point
│   ├── Info.plist              # App configuration
│   ├── Assets.xcassets/        # App icons & images
│   │   ├── AppIcon.appiconset/
│   │   └── TreeImage.imageset/ # Dead tree for offline screen
│   ├── Models/
│   │   └── PetalData.swift     # Splash screen data models
│   ├── Views/
│   │   ├── ContentView.swift   # Main navigation
│   │   ├── SplashScreenView.swift # Animated splash
│   │   ├── WebView.swift       # WKWebView wrapper
│   │   └── OfflineView.swift   # No internet screen
│   └── Managers/
│       ├── HapticsManager.swift # Haptic feedback
│       ├── SoundManager.swift   # Audio synthesis
│       └── NetworkMonitor.swift # Connectivity check
└── README_BUILD.md             # This file
```

## Code Signing & Distribution

### For development (simulator)
No code signing required. Just build and run in the simulator.

### For physical device testing
1. Connect your iPhone to your Mac
2. In Xcode, go to Signing & Capabilities
3. Select your Apple Developer team
4. Xcode will automatically manage provisioning

### For App Store submission
1. Set `CODE_SIGN_STYLE = Manual` in build settings (or via GUI)
2. Create Distribution certificate in Apple Developer Portal
3. Create App Store provisioning profile
4. Archive and upload via Xcode Organizer or xcodebuild

## Bundle Identifier

Default: `com.aistudio.strefy`

This matches the Android application ID. You can change it in:
- `Strefy.xcodeproj/project.pbxproj` - search for `PRODUCT_BUNDLE_IDENTIFIER`

## Comparison with Android Version

| Feature | Android | iOS |
|---------|---------|-----|
| Framework | Jetpack Compose | SwiftUI |
| WebView | Android WebView | WKWebView |
| Network Check | ConnectivityManager | NWPathMonitor |
| Haptics | Vibrator | CoreHaptics |
| Audio | AudioTrack synthesis | AVAudioEngine synthesis |
| Splash Animations | Jetpack Compose Canvas | SwiftUI Canvas |
| Navigation | Compose Navigation | SwiftUI State |
| Tree Image | Drawable resource | Assets.xcassets |

## Notes

- The app uses `NSAllowsArbitraryLoads = true` in Info.plist for the WebView to handle mixed content (same as Android's `MIXED_CONTENT_ALWAYS_ALLOW`)
- The splash screen animation timing matches the Android version exactly (7 seconds total)
- All color values are preserved from the original Android app
- The synthesized bell chime uses the same F# Major pentatonic scale notes

## Support

If you encounter any issues with the build, check:
1. Xcode version is 15.0 or later
2. iOS Deployment Target is set to 15.0+
3. Bundle Identifier is unique
4. Signing certificates are properly configured (for device builds)
