import SwiftUI

/// Small helpers so the drawing code reads like the prototype's SVG.
/// All art uses the same coordinates as the web prototype.
enum Draw {
    static func ellipse(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double) -> Path {
        Path(ellipseIn: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2))
    }

    static func ellipse(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, rotated degrees: Double) -> Path {
        ellipse(cx, cy, rx, ry).applying(rotation(degrees, around: cx, cy))
    }

    static func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, radius: Double = 0) -> Path {
        let r = CGRect(x: x, y: y, width: w, height: h)
        return radius > 0 ? Path(roundedRect: r, cornerRadius: radius) : Path(r)
    }

    static func polygon(_ points: [(Double, Double)]) -> Path {
        var p = Path()
        guard let first = points.first else { return p }
        p.move(to: CGPoint(first.0, first.1))
        for q in points.dropFirst() { p.addLine(to: CGPoint(q.0, q.1)) }
        p.closeSubpath()
        return p
    }

    static func line(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Path {
        var p = Path()
        p.move(to: CGPoint(x1, y1))
        p.addLine(to: CGPoint(x2, y2))
        return p
    }

    static func rotation(_ degrees: Double, around cx: Double, _ cy: Double) -> CGAffineTransform {
        CGAffineTransform(translationX: cx, y: cy)
            .rotated(by: degrees * .pi / 180)
            .translatedBy(x: -cx, y: -cy)
    }
}

extension CGPoint {
    init(_ x: Double, _ y: Double) { self.init(x: x, y: y) }
}

extension GraphicsContext {
    /// Rotates later drawing around a point, like SVG's `rotate(a cx cy)`.
    mutating func rotate(_ degrees: Double, around cx: Double, _ cy: Double) {
        translateBy(x: cx, y: cy)
        rotate(by: .degrees(degrees))
        translateBy(x: -cx, y: -cy)
    }
}
