# App Store listing: Maple's Nook

Everything App Store Connect asks for, ready to copy. Character limits are Apple's; every text below fits.
Fill in the parts in [square brackets].

## App Information (App Store Connect → App Information)

| Field | Value |
| --- | --- |
| Name (30) | Maple's Nook |
| Subtitle (30) | Cozy focus timer with a panda |
| Bundle ID | com.gabby.maplesnook |
| Primary category | Productivity |
| Secondary category | Education |
| Content rights | No, it does not contain, show or access third-party content |
| Age rating | Answer **None / No** to every question → **4+** |
| Privacy Policy URL | https://claude.ai/artifact/73WzMoWzgai5dAoD6VQbsm |

## Pricing and Availability

- **Price:** Free
- **Availability:** all countries or regions
- **In-app purchases:** Pip the hedgehog and Miso the cat, $1.99 each (non-consumable)
- **Subscription:** Nook Plus, monthly $2.99 or yearly $19.99, each with a 1-week free trial (see "Nook Plus" below)

## App Privacy (App Store Connect → App Privacy)

1. **Data collection:** choose **"No, we do not collect data from this app."**
2. Result shown on the App Store: **Data Not Collected**.

Why this is accurate: tasks, focus rounds, treats and the room are stored only on the device. Purchases go through Apple, which the developer doesn't receive data from. There is no account, analytics, advertising or tracking.

## Version 1.0 (App Store tab → iOS App → 1.0)

### Promotional text (170, can be changed anytime without review)

Maple the red panda sits with you while you focus. Break tasks into tiny steps, earn treats, decorate a cozy nook, and keep a gentle streak.

### Description (4000)

Meet Maple, a red panda who is great at sitting still, just not alone.

Maple's Nook is a cozy focus timer for anyone who finds it hard to get started. Pick one small thing, and Maple sits with you while you do it: reading a little book with its tail wrapped while you focus, snacking on bamboo on your breaks, and doing happy hops when you finish.

START SMALL
• Type what you're working on and break it into tiny steps
• During a round, you only see the step that's next
• Choose 5, 15, 25 or 45 minute rounds, with 5 minute breaks

NO GUILT
• Drifted off? Tap "I drifted off" and Maple helps you back in, no penalty
• A gentle streak with a cozy pass, so one missed day doesn't wipe out your progress

A NOOK THAT GROWS WITH YOU
• Every finished round earns treats
• Spend them on a lavender rug, a bamboo pot, string lights, a little bookshelf and more
• Watch your week fill up in Journey, and see where your focus went

CALM SOUNDS, IF YOU WANT THEM
• Optional focus music: Cozy keys (soft piano) or Rainy window (gentle rain)
• It plays only while you focus, fades in and out, and mixes with your own music
• A happy chime when your round is done

ALWAYS WITHIN REACH
• Lock Screen timer and Dynamic Island while a round runs
• Home Screen and Lock Screen widgets with today's minutes and your streak
• A gentle notification when a round or break ends

FRIENDS FOR THE NOOK
Maple comes with the app. Pip the hedgehog and Miso the cat can move in as one-time purchases, each with their own look and lines.

NOOK PLUS (OPTIONAL)
Nook Plus adds the Snowy cabin room with a crackling fire, Fireplace and Ocean waves focus music, a cozy scarf for every friend, and Pip and Miso, plus new rooms, music and outfits as they arrive. Everything else in Maple's Nook is free.

Nook Plus is an auto-renewing subscription, monthly or yearly, with a free trial for new subscribers. Payment is charged to your Apple ID when you confirm (after the trial, if you have one). It renews automatically unless you turn off auto-renew at least 24 hours before the end of the current period. Manage or cancel it anytime in your Apple ID settings.

Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://claude.ai/artifact/73WzMoWzgai5dAoD6VQbsm

PRIVATE BY DESIGN
No account, no ads, no tracking. Everything you enter stays on your iPhone.

### Keywords (100, comma-separated, no spaces after commas)

focus,pomodoro,timer,adhd,study,productivity,red panda,cozy,habit,tasks,widget,planner

### Support URL (required)

https://claude.ai/artifact/73WzMoWzgai5dAoD6VQbsm (the privacy page ends with a support section: maplesnooksupport@gmail.com)

### Marketing URL (optional)

[leave empty for now]

### Copyright

© 2026 [your name or company]

### Version release

Manually release this version (so you choose the launch moment after approval).

## Screenshots

- **Required size:** iPhone 6.9" display, 1320 × 2868 pixels (portrait). App Store Connect scales them down for smaller iPhones.
- **How many:** 3 to 10. We have 7, in this order:
  1. The nook with a task broken into tiny steps
  2. Focusing: Maple reading, the timer and the current step
  3. Round complete: treats earned
  4. Break: Maple snacking on bamboo
  5. Journey: the week's focus and where it went
  6. Sounds: focus music (Cozy keys) and the happy chime
  7. Nook Plus: focusing in the Snowy cabin, Maple in her scarf, Fireplace playing
- **Where:** made on your Mac by the UI test `testAppStoreScreenshots` (see "Making screenshots" below).

## App Review Information

- **Sign-in required:** No
- **Contact:** [your name and phone], maplesnooksupport@gmail.com
- **Notes:**

  > Maple's Nook is a focus timer. No account or sign-in is needed.
  > To try a full round quickly, choose 5 min on the Focus tab and press Start.
  > In-app purchases: open the Room tab. Pip the hedgehog and Miso the cat are one-time purchases that unlock extra companions. "Restore purchases" is in the same tab.
  > Subscription: "Try Nook Plus" at the top of the Room tab opens the Nook Plus screen (monthly or yearly, 1-week free trial). Items marked Plus also open it.
  > The Lock Screen timer appears while a round runs, and widgets can be added from the Home Screen.

- **In-app purchases:** add Pip and Miso to this version's submission (section "In-App Purchases and Subscriptions").

## Export compliance

Already answered in the app: it uses no non-exempt encryption, so App Store Connect won't ask.

## Terms of use

Needed now that Nook Plus is a subscription. Maple's Nook uses **Apple's standard license agreement (EULA)** as its Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

It's linked in three places, which is what App Review checks for:
1. The **app's paywall** (Terms of Service and Privacy Policy links under the plans)
2. The **App Store description** (last lines above)
3. The **privacy page**, which has a Terms of Use section

In App Store Connect → App Information → **License Agreement**, leave Apple's standard agreement selected.

## Nook Plus (App Store Connect → Monetization → Subscriptions)

1. **Create a subscription group** named `Nook Plus`. Add an App Store localization: display name `Nook Plus`.
2. **Add two subscriptions** to it:

   | | Monthly | Yearly |
   | --- | --- | --- |
   | Reference name | Nook Plus Monthly | Nook Plus Yearly |
   | Product ID (must match exactly) | `com.gabby.maplesnook.nookplus.monthly` | `com.gabby.maplesnook.plus.yearly` |
   | Duration | 1 month | 1 year |
   | Price | $2.99 | $19.99 |
   | Display name | Nook Plus Monthly | Nook Plus Yearly |
   | Description | Every room, focus track, companion and outfit. | Every room, focus track, companion and outfit. |

3. For each, under **Subscription Prices → Introductory Offers**, add a **Free trial** of **1 week** for all countries.
4. **Review information:** screenshot of the Nook Plus screen (open it from the Room tab) and the note:
   > Nook Plus unlocks the Snowy cabin room, Fireplace and Ocean waves music, a cozy scarf for every friend, and Pip and Miso. Open the Room tab and tap "Try Nook Plus", or tap any item marked Plus.
5. Add both subscriptions to the version you submit (section "In-App Purchases and Subscriptions"), together with Pip and Miso.

## Making screenshots

On the Mac, in the project folder:

```
xcrun simctl status_bar "iPhone 17 Pro Max" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
TEST_RUNNER_APPSTORE_SCREENSHOTS=1 TEST_RUNNER_SCREENSHOT_DIR=~/Desktop/MaplesNookScreenshots xcodebuild test -project ios/MaplesNook.xcodeproj -scheme MaplesNook -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:MaplesNookUITests/FocusRoundUITests/testAppStoreScreenshots
```

The screenshot mode fills the app with a sample week and a decorated room. It only exists in debug builds.
