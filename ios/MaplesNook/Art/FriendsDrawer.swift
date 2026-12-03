import SwiftUI

/// Draws whichever companion is in the nook. The origin is the bottom center, where they sit.
enum CompanionDrawer {
    static func draw(_ companion: Companion, in ctx: GraphicsContext, mode: CompanionMode, time t: Double, dark: Bool,
                     outfit: Outfit? = nil) {
        switch companion {
        case .maple: MapleDrawer.draw(in: ctx, mode: mode, time: t, dark: dark, outfit: outfit)
        case .pip: FriendsDrawer.drawPip(in: ctx, mode: mode, time: t, dark: dark, outfit: outfit)
        case .miso: FriendsDrawer.drawMiso(in: ctx, mode: mode, time: t, dark: dark, outfit: outfit)
        }
    }
}

/// Pip the hedgehog and Miso the cat, drawn from the same shapes as the web prototype.
enum FriendsDrawer {
    // MARK: Pip

    static func drawPip(in base: GraphicsContext, mode: CompanionMode, time t: Double, dark: Bool, outfit: Outfit? = nil) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        let (ctx, body) = stage(base, mode: mode, t: t)

        body.fill(spikes(cx: 0, cy: -40, r: 36, count: 24, length: 10, offset: 0), with: .color(col(Tones.hogDark)))
        body.fill(spikes(cx: 0, cy: -41, r: 31, count: 22, length: 9, offset: 0.07), with: .color(col(Tones.hog)))
        body.fill(Draw.ellipse(0, -18, 21, 19), with: .color(col(Tones.hogFace)))
        for s in [-1.0, 1.0] {
            body.fill(Draw.ellipse(s * 10, 1, 7, 4), with: .color(col(Tones.hogDark)))
        }

        var head = body
        if mode == .focus { head.translateBy(x: 0, y: 4) }
        for s in [-1.0, 1.0] {
            head.fill(Draw.ellipse(s * 18, -66, 6.5, 6.5), with: .color(col(Tones.hogFace)))
            head.fill(Draw.ellipse(s * 18, -66, 3, 3), with: .color(col(Tones.pink)))
        }
        head.fill(Draw.ellipse(0, -54, 21, 18), with: .color(col(Tones.hogFace)))
        for s in [-1.0, 1.0] {
            head.fill(Draw.ellipse(s * 13, -47, 4, 4), with: .color(col(Tones.pink).opacity(0.55)))
        }
        drawEyes(in: head, y: -57, dx: 8, mode: mode, t: t, dark: dark)
        head.fill(Draw.ellipse(0, -47, 3.8, 3.2), with: .color(col(Tones.ink)))
        var mouth = Path()
        for s in [-1.0, 1.0] {
            mouth.move(to: CGPoint(0, -44))
            mouth.addQuadCurve(to: CGPoint(s * 5, -43), control: CGPoint(s * 3, -41))
        }
        head.stroke(mouth, with: .color(col(Tones.ink)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        if outfit == .scarf { MapleDrawer.drawScarf(in: body, t: t, dark: dark, top: mode == .focus ? -37 : -40, halfWidth: 21) }

        finish(ctx: ctx, body: body, mode: mode, t: t, dark: dark, paw: Tones.hogDark)
    }

    // MARK: Miso

    static func drawMiso(in base: GraphicsContext, mode: CompanionMode, time t: Double, dark: Bool, outfit: Outfit? = nil) {
        func col(_ tone: Tone) -> Color { tone.on(dark: dark) }
        let (ctx, body) = stage(base, mode: mode, t: t)

        var tail = body
        if mode != .rest { tail.rotate(1 + 7 * sin(t * 2 * .pi / 3), around: 26, -6) }
        var tailPath = Path()
        tailPath.move(to: CGPoint(26, -6))
        tailPath.addCurve(to: CGPoint(44, -50), control1: CGPoint(60, -6), control2: CGPoint(62, -42))
        tail.stroke(tailPath, with: .color(col(Tones.cat)), style: StrokeStyle(lineWidth: 9, lineCap: .round))

        body.fill(Draw.ellipse(0, -24, 32, 28), with: .color(col(Tones.cat)))
        body.fill(Draw.ellipse(0, -16, 16, 18), with: .color(col(Tones.catBelly)))
        var stripes = Path()
        for s in [-1.0, 1.0] {
            stripes.move(to: CGPoint(s * 29, -32))
            stripes.addQuadCurve(to: CGPoint(s * 20, -23), control: CGPoint(s * 22, -30))
            stripes.move(to: CGPoint(s * 30, -20))
            stripes.addQuadCurve(to: CGPoint(s * 22, -13), control: CGPoint(s * 24, -19))
        }
        body.stroke(stripes, with: .color(col(Tones.catStripe)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        for s in [-1.0, 1.0] {
            body.fill(Draw.ellipse(s * 12, 2, 9, 5), with: .color(col(Tones.catBelly)))
        }

        var head = body
        if mode == .focus { head.translateBy(x: 0, y: 4) }
        for s in [-1.0, 1.0] {
            head.fill(Draw.polygon([(s * 24, -70), (s * 19, -96), (s * 4, -84)]), with: .color(col(Tones.cat)))
            head.fill(Draw.polygon([(s * 19, -76), (s * 17, -90), (s * 9, -83)]), with: .color(col(Tones.pink)))
        }
        head.fill(Draw.ellipse(0, -62, 26, 26), with: .color(col(Tones.cat)))
        var headStripes = Path()
        headStripes.addPath(Draw.line(-7, -87, -5, -79))
        headStripes.addPath(Draw.line(0, -88, 0, -79))
        headStripes.addPath(Draw.line(7, -87, 5, -79))
        head.stroke(headStripes, with: .color(col(Tones.catStripe)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        for s in [-1.0, 1.0] {
            head.fill(Draw.ellipse(s * 15, -53, 4.5, 4.5), with: .color(col(Tones.pink).opacity(0.55)))
        }
        drawEyes(in: head, y: -63, dx: 10, mode: mode, t: t, dark: dark)
        head.fill(Draw.polygon([(-3, -56), (3, -56), (0, -52)]), with: .color(col(Tones.pink)))
        var mouth = Path()
        for s in [-1.0, 1.0] {
            mouth.move(to: CGPoint(0, -52))
            mouth.addQuadCurve(to: CGPoint(s * 6, -50), control: CGPoint(s * 3, -48))
        }
        head.stroke(mouth, with: .color(col(Tones.ink)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        var whiskers = Path()
        for s in [-1.0, 1.0] {
            whiskers.addPath(Draw.line(s * 14, -55, s * 32, -55))
            whiskers.addPath(Draw.line(s * 14, -52, s * 30, -47))
        }
        head.stroke(whiskers, with: .color(col(Tones.ink).opacity(0.35)), lineWidth: 1.2)
        if outfit == .scarf { MapleDrawer.drawScarf(in: body, t: t, dark: dark, top: -41, halfWidth: 23) }

        finish(ctx: ctx, body: body, mode: mode, t: t, dark: dark, paw: Tones.catBelly)
    }

    // MARK: Shared moves

    /// Hop when happy, and breathe gently. Returns the outer and the breathing context.
    private static func stage(_ base: GraphicsContext, mode: CompanionMode, t: Double) -> (GraphicsContext, GraphicsContext) {
        var ctx = base
        if mode == .happy {
            ctx.translateBy(x: 0, y: -14 * abs(sin(t * .pi / 0.55)))
        }
        let period = mode == .rest ? 5.5 : 3.6
        let b = 0.0125 * (sin(t * 2 * .pi / period) + 1)
        var body = ctx
        body.scaleBy(x: 1 + b, y: 1 - b)
        return (ctx, body)
    }

    /// Book while focusing, hearts when happy, floating Zs while napping on a break.
    private static func finish(ctx: GraphicsContext, body: GraphicsContext, mode: CompanionMode, t: Double, dark: Bool, paw: Tone) {
        switch mode {
        case .focus:
            MapleDrawer.drawBook(in: body, dark: dark, paw: paw)
        case .happy:
            MapleDrawer.drawHearts(in: ctx, t: t, dark: dark)
        case .rest:
            for (i, z) in [(26.0, -92.0, 16.0, "z"), (36, -104, 20, "z"), (48, -118, 24, "Z")].enumerated() {
                let phase = ((t + Double(i) * 0.8) / 2.4).truncatingRemainder(dividingBy: 1)
                var zc = ctx
                zc.opacity = phase < 0.3 ? phase / 0.3 : max(0, 1 - (phase - 0.3) / 0.7)
                zc.draw(Text(z.3)
                            .font(.system(size: z.2, weight: .bold, design: .rounded))
                            .foregroundColor(Tones.muted.on(dark: dark)),
                        at: CGPoint(z.0, z.1 + 8 - 22 * phase))
            }
        case .idle:
            break
        }
    }

    private static func drawEyes(in ctx: GraphicsContext, y: Double, dx: Double, mode: CompanionMode, t: Double, dark: Bool) {
        let ink = Tones.ink.on(dark: dark)
        let style: MapleDrawer.EyeStyle
        switch mode {
        case .idle:
            let phase = t.truncatingRemainder(dividingBy: 5.5)
            style = (phase > 5.2 && phase < 5.38) ? .closed : .open
        case .focus, .rest:
            style = .closed
        case .happy:
            style = .happy
        }
        switch style {
        case .open:
            for s in [-1.0, 1.0] {
                ctx.fill(Draw.ellipse(s * dx, y, 3.4, 4.4), with: .color(ink))
                ctx.fill(Draw.ellipse(s * dx + 1, y - 2, 1.2, 1.2), with: .color(Tones.surface.on(dark: false)))
            }
        case .closed, .happy:
            let lift: Double = style == .closed ? 3 : -6
            let base: Double = style == .closed ? y + 1 : y + 2
            var p = Path()
            for x in [-dx - 4, dx - 4] {
                p.move(to: CGPoint(x, base))
                p.addQuadCurve(to: CGPoint(x + 8, base), control: CGPoint(x + 4, base + lift))
            }
            ctx.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        }
    }

    private static func spikes(cx: Double, cy: Double, r: Double, count n: Int, length: Double, offset: Double) -> Path {
        var points: [(Double, Double)] = []
        for i in 0..<(2 * n) {
            let a = Double(i) * .pi / Double(n) + offset
            let radius = i.isMultiple(of: 2) ? r + length : r
            points.append((cx + cos(a) * radius, cy + sin(a) * radius))
        }
        return Draw.polygon(points)
    }
}
