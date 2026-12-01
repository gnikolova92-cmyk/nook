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

1. Select the **MaplesNook** target, then open **Signing & Capabilities**.
2. Choose your Apple ID under **Team** (a free account works for testing).
3. Change **Bundle Identifier** from `com.example.maplesnook` to something unique, for example `com.yourname.maplesnook`.
4. Select the **MaplesNookWidgets** target and do the same: same Team, and a bundle identifier that starts with the app's, for example `com.yourname.maplesnook.widgets`.
5. Change the App Group `group.com.example.maplesnook` to your own, for example `group.com.yourname.maplesnook`, in three places: `MaplesNook.entitlements`, `MaplesNookWidgets.entitlements` and `AppGroup.id` in `Shared/WidgetSnapshot.swift`.
6. Plug in your iPhone, select it at the top of the window and press **Run**.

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

1. In App Store Connect, create the app, then add two **Non-Consumable** in-app purchases with the product IDs from `Companion.productID` in `MaplesNook/Model/Companion.swift`. Change `com.example.maplesnook` to your own bundle ID in both places, and in `MaplesNook.storekit`.
2. Set their prices and add a display name, description and review screenshot for each.
3. Submit them for review together with the app version that sells them.

The Room tab has a **Restore purchases** button, which Apple requires for non-consumable purchases.

### Widgets on a real iPhone

The widgets get their numbers from the app through an App Group. App Groups need a paid Apple Developer Program membership. With a free Apple ID, the app and Lock Screen timer run, but the Home Screen widgets show zeros.

In debug builds, launch the app with the `-widgetGallery` argument (Product → Scheme → Edit Scheme → Run → Arguments) to see every widget size inside the app.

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
- A notification when a round ends while the app is in the background
- Light and dark mode

## Not built yet

- AI task steps, Apple Watch, focus with a friend
