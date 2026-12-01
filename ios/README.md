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
4. Plug in your iPhone, select it at the top of the window and press **Run**.

### If the project doesn't open

Install XcodeGen and generate a fresh project from `project.yml`. Run these in Terminal, inside the `ios` folder:

```
brew install xcodegen
xcodegen generate
```

## What's in it

| Folder | Contents |
| --- | --- |
| `App/` | App entry point, root layout, colors and fonts |
| `Model/` | Saved state, focus timer, rewards, streak, Maple's lines, notifications |
| `Art/` | Maple and the room, drawn with `Canvas` |
| `Views/` | Focus, Room and Journey tabs, intro, reward sheet, shared components |

## Features

- First-open intro from Maple
- Focus rounds of 5, 15, 25 or 45 minutes with pause, "I drifted off" and end
- Tiny steps for the current task, with the current step shown during a round
- Maple's moods: reading with a wrapped tail while you focus, bamboo snack on breaks, ear twitch when idle, happy hops when you finish
- Treats for finished rounds, spent on room decorations
- Journey tab: today's totals, this week's chart, focus by tag, gentle streak with a cozy pass
- A notification when a round ends while the app is in the background
- Light and dark mode

## Not built yet

- Pip and Miso as unlockable companions (shown as "coming soon")
- AI task steps, Live Activities, widgets, Apple Watch, focus with a friend
- In-app purchases
