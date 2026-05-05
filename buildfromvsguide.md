# Build and Run from Terminal Guide

Use these commands to build and deploy the SwuDashboardAssistance app to the iOS Simulator.

## 1. Build the Project
Run this command from the **swu-assistance/swu-assistance** directory:

```bash
cd "swu-assistance"
xcodebuild -project SwuDashboardAssistance.xcodeproj \
-scheme SwuDashboardAssistance \
-sdk iphonesimulator \
-destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
build
```

## 2. Install and Launch on Simulator
After a successful build, use this combined command to install the app and launch it immediately:

```bash
xcrun simctl install "iPhone 17 Pro" ~/Library/Developer/Xcode/DerivedData/SwuDashboardAssistance-eusyickrzxvojmbgoyklhwnltuuj/Build/Products/Debug-iphonesimulator/SwuDashboardAssistance.app && \
xcrun simctl launch "iPhone 17 Pro" me.SwuDashboardAssistance
```

## 3. One-Liner (Build + Run)
If you want to do everything in one go:

```bash
cd "swu-assistance" && xcodebuild -project SwuDashboardAssistance.xcodeproj -scheme SwuDashboardAssistance -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build && xcrun simctl install "iPhone 17 Pro" ~/Library/Developer/Xcode/DerivedData/SwuDashboardAssistance-eusyickrzxvojmbgoyklhwnltuuj/Build/Products/Debug-iphonesimulator/SwuDashboardAssistance.app && xcrun simctl launch "iPhone 17 Pro" me.SwuDashboardAssistance
```

> [!TIP]
> Make sure the Simulator is open before running these commands. You can open it by running `open -a Simulator`.
