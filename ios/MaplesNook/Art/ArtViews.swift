import SwiftUI

/// The animated nook with Maple on the cushion.
struct RoomScene: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Read model values here so SwiftUI tracks them, not inside the Canvas closure.
        let shown = model.shownDecorations
        let mode = model.mode
        let companion = model.companion
        let theme = model.room
        let outfit = model.outfit
        let dark = scheme == .dark
        let still = reduceMotion

        TimelineView(.animation(minimumInterval: nil, paused: still)) { timeline in
            Canvas { context, size in
                var ctx = context
                let scale = size.width / RoomDrawer.size.width
                ctx.scaleBy(x: scale, y: scale)
                let t = still ? 0 : timeline.date.timeIntervalSinceReferenceDate
                RoomDrawer.draw(in: ctx, shown: shown, companion: companion, theme: theme, outfit: outfit,
                                mode: mode, time: t, dark: dark)
            }
        }
        .aspectRatio(RoomDrawer.size.width / RoomDrawer.size.height, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement()
        .accessibilityLabel("\(companion.name) the \(companion.kind) sitting on a cushion in a cozy room")
    }
}

/// Maple on its own, for the intro and lists.
struct MapleView: View {
    var mode: CompanionMode = .idle
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let dark = scheme == .dark
        let still = reduceMotion
        TimelineView(.animation(minimumInterval: nil, paused: still)) { timeline in
            Canvas { context, size in
                // Maple's art spans x -72...72 and y -126...10.
                let s = min(size.width / 144, size.height / 136)
                var ctx = context
                ctx.translateBy(x: size.width / 2, y: size.height / 2 + 58 * s)
                ctx.scaleBy(x: s, y: s)
                let t = still ? 0 : timeline.date.timeIntervalSinceReferenceDate
                MapleDrawer.draw(in: ctx, mode: mode, time: t, dark: dark)
            }
        }
        .accessibilityHidden(true)
    }
}

/// A companion on its own, for lists. Still, so long lists stay light.
struct CompanionPortrait: View {
    let companion: Companion
    var outfit: Outfit? = nil
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        Canvas { context, size in
            let s = min(size.width / 144, size.height / 136)
            var ctx = context
            ctx.translateBy(x: size.width / 2, y: size.height / 2 + 58 * s)
            ctx.scaleBy(x: s, y: s)
            CompanionDrawer.draw(companion, in: ctx, mode: .idle, time: 0, dark: dark, outfit: outfit)
        }
        .accessibilityHidden(true)
    }
}

/// A small, still picture of a room theme, for the Room tab.
struct RoomThumbnail: View {
    let theme: RoomTheme
    var outfit: Outfit? = nil
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        Canvas { context, size in
            var ctx = context
            let s = size.width / RoomDrawer.size.width
            ctx.scaleBy(x: s, y: s)
            RoomDrawer.draw(in: ctx, shown: [.window, .rug, .plant], companion: .maple, theme: theme,
                            outfit: outfit, mode: .idle, time: 2, dark: dark)
        }
        .aspectRatio(RoomDrawer.size.width / RoomDrawer.size.height, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Maple's face on a purple tile, the same as the app icon.
struct MapleIcon: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        Canvas { context, size in
            var ctx = context
            ctx.scaleBy(x: size.width / 100, y: size.height / 100)
            ctx.fill(Draw.rect(0, 0, 100, 100), with: .color(Tones.accent.on(dark: dark)))
            ctx.fill(Draw.ellipse(50, 46, 38, 38), with: .color(Tones.surface.on(dark: dark).opacity(0.14)))
            ctx.translateBy(x: 50, y: 130)
            ctx.scaleBy(x: 1.32, y: 1.32)
            MapleDrawer.draw(in: ctx, mode: .idle, time: 0, dark: dark)
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// The honey cookie used for treats.
struct TreatIcon: View {
    var body: some View {
        Canvas { context, size in
            var ctx = context
            ctx.scaleBy(x: size.width / 24, y: size.height / 24)
            ctx.fill(Draw.ellipse(12, 12, 8.5, 8.5), with: .color(Theme.honey))
            for (x, y, r) in [(9.0, 10.0, 1.4), (14.5, 9, 1.2), (13, 15, 1.4)] {
                ctx.fill(Draw.ellipse(x, y, r, r), with: .color(Tones.wood.color))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
