import SwiftUI

/// Draws Maple the red panda. The origin is the bottom center, where Maple sits.
/// Maple fits in x -72...72 and y -126...10.
enum MapleDrawer {
    enum EyeStyle { case open, closed, happy }

    static func draw(in base: GraphicsContext, mode: CompanionMode, time t: Double, dark: Bool, outfit: Outfit? = nil) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }

        var ctx = base
        if mode == .happy {
            ctx.translateBy(x: 0, y: -14 * abs(sin(t * .pi / 0.55)))
        }

        // Gentle breathing.
        let period = mode == .rest ? 5.5 : 3.6
        let b = 0.0125 * (sin(t * 2 * .pi / period) + 1)
        var body = ctx
        body.scaleBy(x: 1 + b, y: 1 - b)

        // Tail out and wagging when relaxed, wrapped around the body otherwise.
        let tailOut = mode == .idle || mode == .happy
        if tailOut {
            var tail = body
            tail.rotate(1 + 7 * sin(t * 2 * .pi / 3), around: 24, -8)
            var p = Path()
            p.move(to: CGPoint(24, -8))
            p.addCurve(to: CGPoint(46, -58), control1: CGPoint(62, -4), control2: CGPoint(66, -44))
            ringedStroke(tail, p, width: 16, dash: [7, 9], dark: dark)
        }

        body.fill(Draw.ellipse(0, -24, 31, 27), with: .color(col(Tones.panda)))
        body.fill(Draw.ellipse(0, -14, 18, 16), with: .color(col(Tones.pandaDark)))
        body.fill(Draw.ellipse(-12, 2, 9, 5), with: .color(col(Tones.pandaDark)))
        body.fill(Draw.ellipse(12, 2, 9, 5), with: .color(col(Tones.pandaDark)))

        if !tailOut {
            var p = Path()
            p.move(to: CGPoint(28, -14))
            p.addCurve(to: CGPoint(-12, 9), control1: CGPoint(46, 4), control2: CGPoint(16, 13))
            p.addCurve(to: CGPoint(-28, -10), control1: CGPoint(-27, 7), control2: CGPoint(-33, -2))
            ringedStroke(body, p, width: 13, dash: [6, 8], dark: dark)
        }

        drawHead(in: body, mode: mode, t: t, dark: dark)
        if outfit == .scarf { drawScarf(in: body, t: t, dark: dark, top: -41, halfWidth: 25) }

        if mode == .focus { drawBook(in: body, dark: dark) }
        if mode == .rest { drawBamboo(in: body, dark: dark) }
        if mode == .happy { drawHearts(in: ctx, t: t, dark: dark) }
    }

    private static func ringedStroke(_ ctx: GraphicsContext, _ path: Path, width: Double, dash: [CGFloat], dark: Bool) {
        ctx.stroke(path, with: .color(Tones.panda.on(dark: dark)),
                   style: StrokeStyle(lineWidth: width, lineCap: .round))
        ctx.stroke(path, with: .color(Tones.pandaDark.on(dark: dark)),
                   style: StrokeStyle(lineWidth: width, lineCap: .butt, dash: dash, dashPhase: 10))
    }

    private static func drawHead(in base: GraphicsContext, mode: CompanionMode, t: Double, dark: Bool) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }

        var head = base
        switch mode {
        case .focus: head.translateBy(x: 0, y: 4)                         // looking down at the book
        case .rest: head.translateBy(x: 0, y: 1 + sin(t * 2 * .pi / 0.6)) // munching
        default: break
        }

        var leftEar = head
        if mode == .idle { leftEar.rotate(earTwitch(t), around: -7, -66) }
        drawEar(in: leftEar, side: -1, dark: dark)
        drawEar(in: head, side: 1, dark: dark)

        head.fill(Draw.ellipse(0, -61, 28, 24), with: .color(col(Tones.panda)))
        let white = col(Tones.pandaWhite)
        for s in [-1.0, 1.0] {
            head.fill(Draw.ellipse(s * 16, -51, 9.5, 7.5), with: .color(white))
        }
        head.fill(Draw.ellipse(0, -49, 9, 7), with: .color(white))
        for s in [-1.0, 1.0] {
            head.fill(Draw.ellipse(s * 10, -74, 4.5, 3), with: .color(white))
        }

        var tears = Path()
        for s in [-1.0, 1.0] {
            tears.move(to: CGPoint(s * 10, -58))
            tears.addQuadCurve(to: CGPoint(s * 15, -49), control: CGPoint(s * 11, -53))
        }
        head.stroke(tears, with: .color(col(Tones.pandaDark)), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        drawEyes(in: head, style: eyeStyle(mode, t), dark: dark)

        head.fill(Draw.ellipse(0, -53, 4, 3), with: .color(col(Tones.ink)))
        var mouth = Path()
        mouth.move(to: CGPoint(0, -50))
        mouth.addQuadCurve(to: CGPoint(-6, -48), control: CGPoint(-3, -46))
        mouth.move(to: CGPoint(0, -50))
        mouth.addQuadCurve(to: CGPoint(6, -48), control: CGPoint(3, -46))
        head.stroke(mouth, with: .color(col(Tones.ink)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
    }

    private static func drawEar(in ctx: GraphicsContext, side s: Double, dark: Bool) {
        var outer = Path()
        outer.move(to: CGPoint(s * 27, -66))
        outer.addQuadCurve(to: CGPoint(s * 7, -84), control: CGPoint(s * 30, -95))
        outer.closeSubpath()
        ctx.fill(outer, with: .color(Tones.panda.on(dark: dark)))

        var inner = Path()
        inner.move(to: CGPoint(s * 23, -71))
        inner.addQuadCurve(to: CGPoint(s * 11, -83), control: CGPoint(s * 25, -88))
        inner.closeSubpath()
        ctx.fill(inner, with: .color(Tones.pandaWhite.on(dark: dark)))
    }

    static func eyeStyle(_ mode: CompanionMode, _ t: Double) -> EyeStyle {
        switch mode {
        case .idle:
            let phase = t.truncatingRemainder(dividingBy: 5.5)
            return (phase > 5.2 && phase < 5.38) ? .closed : .open
        case .focus:
            return .closed
        case .rest, .happy:
            return .happy
        }
    }

    private static func drawEyes(in ctx: GraphicsContext, style: EyeStyle, dark: Bool) {
        let ink = Tones.ink.on(dark: dark)
        switch style {
        case .open:
            for s in [-1.0, 1.0] {
                ctx.fill(Draw.ellipse(s * 10, -63, 3.4, 4.4), with: .color(ink))
                ctx.fill(Draw.ellipse(s * 10 + 1, -65, 1.2, 1.2), with: .color(Tones.surface.on(dark: false)))
            }
        case .closed, .happy:
            let lift: Double = style == .closed ? 3 : -6
            let y: Double = style == .closed ? -62 : -61
            var p = Path()
            for x in [-14.0, 6.0] {
                p.move(to: CGPoint(x, y))
                p.addQuadCurve(to: CGPoint(x + 8, y), control: CGPoint(x + 4, y + lift))
            }
            ctx.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        }
    }

    /// A striped knit scarf around the neck, with one end hanging down.
    /// `top` is where the neck wrap starts and `halfWidth` how far it reaches each side.
    /// Every companion wears the same scarf, sized to their neck.
    static func drawScarf(in ctx: GraphicsContext, t: Double, dark: Bool, top y0: Double, halfWidth w: Double) {
        let red = Tones.scarf.on(dark: dark)
        let cream = Tones.pandaWhite.on(dark: dark)
        // Hanging end, swaying a little.
        var end = ctx
        let k = w / 25
        end.rotate(2 * sin(t * 2 * .pi / 4), around: 12 * k, y0 + 7)
        let tail = Draw.rect(8 * k, y0 + 5, 10, 24, radius: 3)
        end.fill(tail, with: .color(red))
        var tailStripes = Path()
        for y in [y0 + 13, y0 + 20] { tailStripes.addPath(Draw.line(8 * k, y, 8 * k + 10, y)) }
        end.stroke(tailStripes, with: .color(cream), lineWidth: 2.5)
        // Wrap around the neck.
        let wrap = Draw.rect(-w, y0, 2 * w, 10, radius: 5)
        ctx.fill(wrap, with: .color(red))
        var stripes = Path()
        for x in [-15.0, -3.0, 9.0, 20.0] { stripes.addPath(Draw.line(x * k, y0, x * k - 2, y0 + 10)) }
        var striped = ctx
        striped.clip(to: wrap)
        striped.stroke(stripes, with: .color(cream), lineWidth: 3)
    }

    static func drawBook(in ctx: GraphicsContext, dark: Bool, paw: Tone = Tones.pandaDark) {
        let accent = Tones.accent.on(dark: dark)
        let cover = Draw.polygon([(-22, -24), (0, -20), (22, -24), (22, -2), (0, 2), (-22, -2)])
        ctx.fill(cover, with: .color(Tones.surface.on(dark: dark)))
        ctx.stroke(cover, with: .color(accent), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
        ctx.stroke(Draw.line(0, -20, 0, 2), with: .color(accent), lineWidth: 2)
        var text = Path()
        for (x1, y, x2) in [(-17.0, -17.0, -5.0), (-17, -12, -5), (-17, -7, -8), (5, -17, 17), (5, -12, 17), (5, -7, 13)] {
            text.move(to: CGPoint(x1, y))
            text.addLine(to: CGPoint(x2, y))
        }
        ctx.stroke(text, with: .color(Tones.line.on(dark: dark)), lineWidth: 1.6)
        for s in [-1.0, 1.0] {
            ctx.fill(Draw.ellipse(s * 14, 0, 7, 4.5), with: .color(paw.on(dark: dark)))
        }
    }

    private static func drawBamboo(in ctx: GraphicsContext, dark: Bool) {
        let leaf = Tones.leaf.on(dark: dark)
        ctx.stroke(Draw.line(8, 2, -20, -50), with: .color(leaf), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        var nodes = Path()
        for (x, y) in [(-1.0, -12.0), (-8, -26), (-15, -40)] {
            nodes.move(to: CGPoint(x, y))
            nodes.addLine(to: CGPoint(x + 6, y - 3))
        }
        ctx.stroke(nodes, with: .color(Tones.pandaDark.on(dark: dark).opacity(0.35)), lineWidth: 2)
        ctx.fill(Draw.ellipse(-27, -50, 9, 3.5, rotated: -30), with: .color(leaf))
        ctx.fill(Draw.ellipse(-22, -59, 8, 3, rotated: -70), with: .color(leaf))
        ctx.fill(Draw.ellipse(3, -6, 8, 5), with: .color(Tones.pandaDark.on(dark: dark)))
    }

    static func drawHearts(in base: GraphicsContext, t: Double, dark: Bool) {
        for (i, pos) in [(-38.0, -96.0), (38.0, -104.0)].enumerated() {
            let phase = ((t + Double(i) * 0.5) / 1.6).truncatingRemainder(dividingBy: 1)
            var ctx = base
            ctx.opacity = phase < 0.3 ? phase / 0.3 : max(0, 1 - (phase - 0.3) / 0.7)
            ctx.translateBy(x: 0, y: 8 - 22 * phase)
            ctx.fill(heart(pos.0, pos.1), with: .color(Tones.pink.on(dark: dark)))
        }
    }

    private static func heart(_ x: Double, _ y: Double) -> Path {
        var p = Path()
        p.move(to: CGPoint(x, y))
        p.addCurve(to: CGPoint(x, y + 8), control1: CGPoint(x - 4, y - 6), control2: CGPoint(x - 12, y))
        p.addCurve(to: CGPoint(x, y), control1: CGPoint(x + 12, y), control2: CGPoint(x + 4, y - 6))
        p.closeSubpath()
        return p
    }

    /// Ear twitch every 7 seconds, in degrees.
    static func earTwitch(_ t: Double) -> Double {
        let p = t.truncatingRemainder(dividingBy: 7) / 7
        func lerp(_ a: Double, _ b: Double, _ from: Double, _ to: Double) -> Double {
            a + (b - a) * (p - from) / (to - from)
        }
        switch p {
        case ..<0.88: return 0
        case ..<0.91: return lerp(0, -14, 0.88, 0.91)
        case ..<0.94: return lerp(-14, 0, 0.91, 0.94)
        case ..<0.96: return lerp(0, -9, 0.94, 0.96)
        default: return lerp(-9, 0, 0.96, 1)
        }
    }
}
