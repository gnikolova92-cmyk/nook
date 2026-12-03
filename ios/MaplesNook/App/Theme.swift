import SwiftUI
import UIKit

/// A color with a light and a dark value. Matches the tokens in the web prototype.
struct Tone {
    let light: UInt32
    let dark: UInt32

    /// Follows the system appearance automatically. Use in regular views.
    var color: Color {
        let l = light, d = dark
        return Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? d : l)
        })
    }

    /// A fixed color for one appearance. Use inside `Canvas` drawing.
    func on(dark isDark: Bool) -> Color {
        Color(uiColor: UIColor(hex: isDark ? dark : light))
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

enum Tones {
    static let ink = Tone(light: 0x29243F, dark: 0xECEAF7)
    static let muted = Tone(light: 0x6B6688, dark: 0xA39FBD)
    static let surface = Tone(light: 0xFFFFFF, dark: 0x1F1C2C)
    static let surface2 = Tone(light: 0xF3F2FB, dark: 0x29263B)
    static let line = Tone(light: 0xE1DEF1, dark: 0x37334F)
    static let accent = Tone(light: 0x6B4BA8, dark: 0xB49DF2)
    static let accentInk = Tone(light: 0xFFFFFF, dark: 0x1C1531)
    static let accentSoft = Tone(light: 0xECE6F8, dark: 0x2F2850)
    static let honey = Tone(light: 0xF2B544, dark: 0xF5C35F)
    static let leaf = Tone(light: 0x5C9E69, dark: 0x5A9A66)
    static let pink = Tone(light: 0xF19AAB, dark: 0xE58C9E)
    static let wall = Tone(light: 0xDCE3F6, dark: 0x2C2F4E)
    static let wallDot = Tone(light: 0xCAD3EE, dark: 0x353A5E)
    static let floor = Tone(light: 0xD3A880, dark: 0x5B4335)
    static let floorLine = Tone(light: 0xBE926B, dark: 0x4B362A)
    static let wood = Tone(light: 0x93664A, dark: 0x7B5339)
    static let sky = Tone(light: 0xBFE2F6, dark: 0x1B2452)
    static let rug = Tone(light: 0xBBA6E6, dark: 0x5D4D8E)
    static let fish = Tone(light: 0xF0A35E, dark: 0xE59852)
    static let panda = Tone(light: 0xCF5B2C, dark: 0xC9582D)
    static let pandaDark = Tone(light: 0x5B2B1E, dark: 0x3E1E15)
    static let pandaWhite = Tone(light: 0xFFF5E8, dark: 0xF3E3CF)
    static let cat = Tone(light: 0xF0A35E, dark: 0xE59852)
    static let catStripe = Tone(light: 0xD27D38, dark: 0xB6682B)
    static let catBelly = Tone(light: 0xFCE6CC, dark: 0xF2D3B0)
    static let hog = Tone(light: 0x8C6649, dark: 0x86624A)
    static let hogDark = Tone(light: 0x664833, dark: 0x5A3F2D)
    static let hogFace = Tone(light: 0xF3DDBB, dark: 0xE9CFA9)
    // Snowy cabin
    static let logWall = Tone(light: 0xC0946A, dark: 0x5C4030)
    static let logLine = Tone(light: 0x9E7350, dark: 0x45301F)
    static let cabinFloor = Tone(light: 0x8F6A4B, dark: 0x3E2B1F)
    static let cabinFloorLine = Tone(light: 0x765639, dark: 0x302117)
    static let winterSky = Tone(light: 0xC8D7EC, dark: 0x1A2348)
    static let snow = Tone(light: 0xFFFFFF, dark: 0xE4E9F5)
    static let stone = Tone(light: 0xA19FAB, dark: 0x5F5D6B)
    static let stoneDark = Tone(light: 0x7C7A86, dark: 0x45434F)
    static let flame = Tone(light: 0xF07A2A, dark: 0xF08A3A)
    static let ember = Tone(light: 0xD8452B, dark: 0xD8553B)
    // The cozy scarf
    static let scarf = Tone(light: 0xC9443F, dark: 0xB94440)
}

enum Theme {
    static let ink = Tones.ink.color
    static let muted = Tones.muted.color
    static let surface = Tones.surface.color
    static let surface2 = Tones.surface2.color
    static let line = Tones.line.color
    static let accent = Tones.accent.color
    static let accentInk = Tones.accentInk.color
    static let accentSoft = Tones.accentSoft.color
    static let honey = Tones.honey.color
    static let leaf = Tones.leaf.color
    static let pink = Tones.pink.color
}

extension Font {
    /// Rounded, heavy display type for headings and numbers.
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    /// Maple's handwritten voice in the speech bubble.
    static func hand(_ size: CGFloat) -> Font { .custom("Noteworthy-Bold", size: size) }
}

extension FocusTag {
    var color: Color {
        switch self {
        case .study: return Theme.accent
        case .work: return Theme.honey
        case .chores: return Theme.leaf
        case .creative: return Theme.pink
        }
    }
}

extension Decoration {
    var swatch: Color {
        switch self {
        case .window: return Tones.sky.color
        case .rug: return Tones.rug.color
        case .yarn: return Theme.pink
        case .plant: return Theme.leaf
        case .art: return Tones.fish.color
        case .lamp, .lights: return Theme.honey
        case .shelf: return Tones.wood.color
        }
    }
}
