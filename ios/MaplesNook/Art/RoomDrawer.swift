import SwiftUI

/// Draws the nook in a 360 x 250 space, with the chosen companion on the cushion.
enum RoomDrawer {
    static let size = CGSize(width: 360, height: 250)

    static func draw(in ctx: GraphicsContext, shown: Set<Decoration>, companion: Companion = .maple,
                     mode: CompanionMode, time t: Double, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }

        // Wall with a dotted pattern, floor with planks.
        ctx.fill(Draw.rect(0, 0, 360, 186), with: .color(col(Tones.wall)))
        var dots = Path()
        for x in stride(from: 4.0, to: 360, by: 16) {
            for y in stride(from: 4.0, to: 186, by: 16) {
                dots.addEllipse(in: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2))
            }
        }
        ctx.fill(dots, with: .color(col(Tones.wallDot)))
        ctx.fill(Draw.rect(0, 184, 360, 66), with: .color(col(Tones.floor)))
        var planks = Path()
        for (x1, y1, x2, y2) in [(0.0, 206.0, 360.0, 206.0), (0, 229, 360, 229),
                                 (70, 184, 70, 206), (230, 184, 230, 206), (140, 206, 140, 229),
                                 (300, 206, 300, 229), (40, 229, 40, 250), (250, 229, 250, 250)] {
            planks.move(to: CGPoint(x1, y1))
            planks.addLine(to: CGPoint(x2, y2))
        }
        ctx.stroke(planks, with: .color(col(Tones.floorLine)), lineWidth: 1.5)
        ctx.fill(Draw.rect(0, 180, 360, 6), with: .color(col(Tones.wood).opacity(0.55)))

        if shown.contains(.lights) { drawLights(ctx, t: t, dark: dark) }
        if shown.contains(.window) { drawWindow(ctx, dark: dark) }
        if shown.contains(.art) { drawArt(ctx, dark: dark) }
        if shown.contains(.shelf) { drawShelf(ctx, dark: dark) }
        if shown.contains(.lamp) { drawLamp(ctx, t: t, dark: dark) }
        if shown.contains(.plant) { drawBambooPot(ctx, t: t, dark: dark) }
        if shown.contains(.rug) {
            ctx.fill(Draw.ellipse(180, 230, 122, 17), with: .color(col(Tones.rug)))
            ctx.stroke(Draw.ellipse(180, 230, 108, 12), with: .color(col(Tones.surface).opacity(0.55)),
                       style: StrokeStyle(lineWidth: 2, dash: [5, 6]))
        }
        if shown.contains(.yarn) { drawYarn(ctx, dark: dark) }

        // Cushion.
        ctx.fill(Draw.ellipse(180, 224, 48, 12), with: .color(col(Tones.accent)))
        ctx.fill(Draw.ellipse(180, 219, 43, 9), with: .color(col(Tones.surface).opacity(0.18)))

        var friend = ctx
        friend.translateBy(x: 180, y: 222)
        CompanionDrawer.draw(companion, in: friend, mode: mode, time: t, dark: dark)
    }

    private static func drawLights(_ ctx: GraphicsContext, t: Double, dark: Bool) {
        var wire = Path()
        wire.move(to: CGPoint(0, 12))
        wire.addQuadCurve(to: CGPoint(180, 16), control: CGPoint(90, 42))
        wire.addQuadCurve(to: CGPoint(360, 12), control: CGPoint(270, -10))
        ctx.stroke(wire, with: .color(Tones.ink.on(dark: dark).opacity(0.35)), lineWidth: 1.5)
        let bulbs: [(Double, Double)] = [(22, 20), (58, 28), (96, 30), (134, 25), (170, 18),
                                         (206, 12), (244, 10), (282, 14), (320, 20), (350, 16)]
        for (i, b) in bulbs.enumerated() {
            let shift = i.isMultiple(of: 2) ? 0 : Double.pi
            let alpha = 0.725 + 0.275 * cos(t * 2 * .pi / 2.4 + shift)
            ctx.fill(Draw.ellipse(b.0, b.1, 4, 4), with: .color(Tones.honey.on(dark: dark).opacity(alpha)))
        }
    }

    private static func drawWindow(_ ctx: GraphicsContext, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        ctx.fill(Draw.rect(34, 40, 96, 84, radius: 6), with: .color(col(Tones.wood)))
        ctx.fill(Draw.rect(40, 46, 84, 72), with: .color(col(Tones.sky)))
        if dark {
            ctx.fill(Draw.ellipse(100, 64, 10, 10), with: .color(col(Tones.honey)))
            ctx.fill(Draw.ellipse(106, 60, 9, 9), with: .color(col(Tones.sky)))
            for (x, y, r) in [(56.0, 62.0, 1.4), (70, 90, 1.2), (110, 98, 1.4), (58, 104, 1.0)] {
                ctx.fill(Draw.ellipse(x, y, r, r), with: .color(col(Tones.honey)))
            }
        } else {
            ctx.fill(Draw.ellipse(104, 64, 10, 10), with: .color(col(Tones.honey)))
            ctx.fill(Draw.ellipse(62, 78, 14, 6), with: .color(col(Tones.surface).opacity(0.85)))
            ctx.fill(Draw.ellipse(72, 74, 9, 6), with: .color(col(Tones.surface).opacity(0.85)))
        }
        var mullions = Path()
        mullions.addPath(Draw.line(82, 46, 82, 118))
        mullions.addPath(Draw.line(40, 82, 124, 82))
        ctx.stroke(mullions, with: .color(col(Tones.wood)), lineWidth: 3)
        ctx.fill(Draw.rect(28, 122, 108, 6, radius: 2), with: .color(col(Tones.wood)))
    }

    private static func drawArt(_ ctx: GraphicsContext, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        ctx.fill(Draw.rect(246, 44, 58, 46, radius: 3), with: .color(col(Tones.wood)))
        ctx.fill(Draw.rect(251, 49, 48, 36), with: .color(col(Tones.surface2)))
        ctx.fill(Draw.ellipse(272, 67, 11, 7), with: .color(col(Tones.fish)))
        ctx.fill(Draw.polygon([(282, 67), (291, 60), (291, 74)]), with: .color(col(Tones.fish)))
        ctx.fill(Draw.ellipse(266, 65, 1.4, 1.4), with: .color(col(Tones.ink)))
        ctx.fill(Draw.ellipse(258, 56, 2, 2), with: .color(col(Tones.sky)))
        ctx.fill(Draw.ellipse(262, 52, 1.4, 1.4), with: .color(col(Tones.sky)))
    }

    private static func drawShelf(_ ctx: GraphicsContext, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        ctx.fill(Draw.rect(214, 122, 108, 6, radius: 2), with: .color(col(Tones.wood)))
        ctx.fill(Draw.rect(222, 98, 9, 24, radius: 1.5), with: .color(col(Tones.accent)))
        ctx.fill(Draw.rect(232, 102, 8, 20, radius: 1.5), with: .color(col(Tones.honey)))
        ctx.fill(Draw.rect(241, 96, 10, 26, radius: 1.5), with: .color(col(Tones.leaf)))
        ctx.fill(Draw.rect(252, 104, 8, 18, radius: 1.5).applying(Draw.rotation(12, around: 256, 122)),
                 with: .color(col(Tones.pink)))
        ctx.fill(Draw.polygon([(292, 122), (310, 122), (308, 110), (294, 110)]), with: .color(col(Tones.rug)))
        ctx.fill(Draw.ellipse(301, 106, 7, 9), with: .color(col(Tones.leaf)))
    }

    private static func drawLamp(_ ctx: GraphicsContext, t: Double, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        let honey = col(Tones.honey)
        var glow = ctx
        glow.opacity = 0.875 + 0.125 * cos(t * 2 * .pi / 4)
        glow.fill(Draw.ellipse(324, 96, 74, 74),
                  with: .radialGradient(Gradient(colors: [honey.opacity(0.6), honey.opacity(0)]),
                                        center: CGPoint(324, 96), startRadius: 0, endRadius: 74))
        let pole = col(Tones.ink).opacity(0.7)
        ctx.stroke(Draw.line(324, 98, 324, 234), with: .color(pole), lineWidth: 3)
        ctx.fill(Draw.ellipse(324, 236, 14, 4), with: .color(pole))
        ctx.fill(Draw.polygon([(306, 100), (342, 100), (334, 74), (314, 74)]), with: .color(honey))
    }

    private static func drawBambooPot(_ ctx: GraphicsContext, t: Double, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        let leaf = col(Tones.leaf)
        var stalks = ctx
        stalks.rotate(1.25 * (1 - cos(t * 2 * .pi / 6)), around: 35, 210)
        stalks.fill(Draw.rect(24, 150, 5, 60, radius: 2), with: .color(leaf))
        stalks.fill(Draw.rect(33, 138, 5, 72, radius: 2), with: .color(leaf))
        stalks.fill(Draw.rect(42, 158, 5, 52, radius: 2), with: .color(leaf))
        var nodes = Path()
        for (x, y) in [(24.0, 172.0), (24, 192), (33, 160), (33, 184), (42, 178), (42, 196)] {
            nodes.addPath(Draw.line(x, y, x + 5, y))
        }
        stalks.stroke(nodes, with: .color(col(Tones.surface).opacity(0.45)), lineWidth: 1.5)
        for (x, y, rx, ry, a) in [(18.0, 152.0, 9.0, 3.0, -30.0), (45, 140, 9, 3, 30), (53, 160, 8, 3, 25), (27, 136, 8, 3, -45)] {
            stalks.fill(Draw.ellipse(x, y, rx, ry, rotated: a), with: .color(leaf))
        }
        ctx.fill(Draw.polygon([(18, 206), (50, 206), (46, 238), (22, 238)]), with: .color(col(Tones.accent)))
        ctx.fill(Draw.rect(16, 204, 36, 6, radius: 2), with: .color(col(Tones.accent)))
    }

    private static func drawYarn(_ ctx: GraphicsContext, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        let pink = col(Tones.pink)
        var thread = Path()
        thread.move(to: CGPoint(292, 238))
        thread.addQuadCurve(to: CGPoint(314, 240), control: CGPoint(302, 246))
        thread.addQuadCurve(to: CGPoint(332, 244), control: CGPoint(326, 234))
        ctx.stroke(thread, with: .color(pink), lineWidth: 2)
        ctx.fill(Draw.ellipse(284, 232, 11, 11), with: .color(pink))
        var strands = Path()
        strands.move(to: CGPoint(276, 226)); strands.addQuadCurve(to: CGPoint(290, 240), control: CGPoint(284, 230))
        strands.move(to: CGPoint(278, 236)); strands.addQuadCurve(to: CGPoint(292, 224), control: CGPoint(284, 226))
        strands.move(to: CGPoint(281, 222)); strands.addQuadCurve(to: CGPoint(285, 242), control: CGPoint(279, 232))
        ctx.stroke(strands, with: .color(col(Tones.surface).opacity(0.6)), lineWidth: 1.5)
    }
}
