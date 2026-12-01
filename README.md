# Maple's Nook

A cozy focus-timer app prototype starring **Maple the red panda**. Maple sits with you while you work. Finished rounds earn treats, and you spend them decorating the nook and unlocking friends.

## What's here

- `index.html`: the clickable web prototype. Open it in a browser and tick **Demo speed** so each minute lasts one second.
- `ios/`: the native iPhone app in SwiftUI. See [ios/README.md](ios/README.md) to run it in Xcode.

## What's in the web prototype

- **Intro:** Maple greets you on first open.
- **Focus:** pick a task and a tag, break the task into tiny steps, then run a 5/15/25/45-minute round with pause, "I drifted off" and end. Maple wraps its tail and reads along.
- **Breaks:** Maple snacks on bamboo while you rest.
- **Room:** buy decorations (bamboo pot, lamp, string lights and more) and unlock friends: Pip the hedgehog (200 treats) and Miso the cat (300 treats).
- **Journey:** today's minutes and rounds, a weekly chart (earlier days are sample data), focus by tag, and a gentle streak with a weekly "cozy pass".

Progress is saved in the browser's localStorage.

## Next steps

- iPhone app: unlockable friends, widgets, Live Activities, Apple Watch, in-app purchases
- AI-generated task steps instead of templates
- Focus with a friend (shared rooms)
- More companions and rooms as paid packs
