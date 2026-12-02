# Maple's Nook for iPhone

The native SwiftUI app. Maple and the room are drawn in code with SwiftUI `Canvas`, using the same shapes and colors as the web prototype in `../index.html`.

## Requirements

- A Mac with **Xcode 16 or newer**
- iOS 17 or newer (the simulator is fine)

## Run it

1. Open `ios/MaplesNook.xcodeproj` in Xcode.
2. Pick an iPhone simulator at the top of the window, for example iPhone 16.
3. Press **Run** (Cmd + R).

In debug builds, the Focus tab has a **Demo speed** switch so each minute lasts one second.

### Run it on your own iPhone

The project uses the bundle ID `com.gabby.maplesnook` (widgets: `com.gabby.maplesnook.widgets`) and the App Group `group.com.gabby.maplesnook`.

1. Signing uses team `6A9S9J8CGX` with automatic signing. Make sure Xcode is signed in to that team's Apple ID in **Xcode → Settings → Accounts**.
2. Plug in your iPhone, select it at the top of the window and press **Run**.

### TestFlight

1. In [App Store Connect](https://appstoreconnect.apple.com), create the app with the bundle ID `com.gabby.maplesnook`.
2. In Xcode, choose **Product → Archive**, then **Distribute App → App Store Connect → Upload**.
3. When the build finishes processing in App Store Connect, add yourself as a tester under **TestFlight** and install it with the TestFlight app on your iPhone.

### If the project doesn't open

Install XcodeGen and generate a fresh project from `project.yml`. Run these in Terminal, inside the `ios` folder:

```
brew install xcodegen
xcodegen generate
```

### In-app purchases

Pip and Miso are one-time purchases (non-consumable in-app purchases). In the simulator they're sold by a test App Store set up in `MaplesNookTests/MaplesNook.storekit`, so no real money is involved. The shared scheme uses that file when you press Run. The UI tests keep an identical copy in `MaplesNookUITests/MaplesNook.storekit`; change both together.

Test purchases can't be undone by the tests themselves: they live in Xcode's test App Store, and only Xcode can delete them. So `testBuyingPipUnlocksIt` passes once, and later runs **skip** it (and `testFriendsStartLocked`) with a message until you delete the purchase in Xcode: run the app (Cmd + R), then **Debug → StoreKit → Manage Transactions…**, select the purchase and delete it.

Known quirk: on some brand-new simulators, Apple's test App Store doesn't return the products to tests, so `testPricesLoadForPipAndMiso` and `testBuyingPipUnlocksIt` fail with "Prices did not load". This is a test-environment issue, not an app bug; the purchase tests pass on the iPhone 17 Pro simulator used during development. If it happens, run the app once from Xcode with **Run** (which uses the scheme's StoreKit file) and buy a friend by hand, or use that simulator.

To sell them for real:

1. In App Store Connect, create the app, then add two **Non-Consumable** in-app purchases with the product IDs `com.gabby.maplesnook.pip` and `com.gabby.maplesnook.miso` (from `Companion.productID` in `MaplesNook/Model/Companion.swift`).
2. Set their prices and add a display name, description and review screenshot for each.
3. Submit them for review together with the app version that sells them.

The Room tab has a **Restore purchases** button, which Apple requires for non-consumable purchases.

### Widgets on a real iPhone

The widgets get their numbers from the app through an App Group. App Groups need a paid Apple Developer Program membership. With a free Apple ID, the app and Lock Screen timer run, but the Home Screen widgets show zeros.

In debug builds, launch the app with the `-widgetGallery` argument (Product → Scheme → Edit Scheme → Run → Arguments) to see every widget size inside the app.

### Sounds

Every sound is generated from scratch by `tools/make_sounds.py` (no outside music or samples). To change or regenerate them:

```
pip install numpy imageio-ffmpeg
python tools/make_sounds.py ios/MaplesNook/Sounds
```

## Tests

Run the UI tests with **Cmd + U** in Xcode, or from the project folder:

```
xcodebuild test -project ios/MaplesNook.xcodeproj -scheme MaplesNook -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## What's in it

| Folder | Contents |
| --- | --- |
| `App/` | App entry point, root layout, colors and fonts |
| `Model/` | Saved state, focus timer, rewards, streak, Maple's lines, notifications |
| `Art/` | Maple and the room, drawn with `Canvas` |
| `Views/` | Focus, Room and Journey tabs, intro, reward sheet, shared components |
| `../Shared/` | Shared by the app and the widget extension: Lock Screen timer data, widget data and widget views, Maple's face |
| `../MaplesNookWidgets/` | Widget extension: Home Screen and Lock Screen widgets, Lock Screen timer and Dynamic Island |
| `../MaplesNookTests/` | Unit tests for buying, restoring and refunding friends, with the test App Store |
| `../MaplesNookUITests/` | UI tests that walk through a focus round, the Lock Screen timer, widgets and the Room tab |

## Features

- First-open intro from Maple
- Focus rounds of 5, 15, 25 or 45 minutes with pause, "I drifted off" and end
- Tiny steps for the current task, with the current step shown during a round
- Maple's moods: reading with a wrapped tail while you focus, bamboo snack on breaks, ear twitch when idle, happy hops when you finish
- Treats for finished rounds, spent on room decorations
- Journey tab: today's totals, this week's chart, focus by tag, gentle streak with a cozy pass
- Lock Screen timer (Live Activity) and Dynamic Island: countdown, Maple, the current step, and a progress bar; it shows paused rounds and "Round complete!" when time is up
- Home Screen widgets: small (Maple, minutes today, streak) and medium (adds this week's bars)
- Lock Screen widgets: round (minutes today), rectangular (minutes and streak) and one-line
- Pip the hedgehog and Miso the cat as one-time in-app purchases, each with their own look and lines, plus Restore purchases
- Nook Plus subscription (monthly or yearly, 1-week free trial) through Apple's subscription screen: Snowy cabin room, Fireplace and Ocean waves music, Maple's scarf, and Pip and Miso. Plus items show a lock and open the paywall; if Plus ends, the app quietly goes back to the free room, music and outfit
- Optional focus music (Cozy keys, Rainy window) during rounds, with a mute button; it keeps playing with the phone locked and mixes with other audio
- A happy chime when a round ends (and a softer one after a break), also used as the notification sound; it can be turned off
- A notification when a round ends while the app is in the background
- Light and dark mode

## Not built yet

- AI task steps, Apple Watch, focus with a friend
