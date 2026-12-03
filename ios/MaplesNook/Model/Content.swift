import Foundation

/// What Maple is doing right now. Drives the artwork and the speech bubble.
enum CompanionMode: Equatable {
    case idle, focus, rest, happy
}

enum AppTab: Hashable {
    case focus, room, journey
}

enum FocusTag: String, CaseIterable, Codable, Identifiable {
    case study = "Study"
    case work = "Work"
    case chores = "Chores"
    case creative = "Creative"

    var id: String { rawValue }

    /// Starter steps for "Break it into tiny steps". `{x}` is replaced with the task.
    /// Later these can come from an AI model that tailors them to the task.
    var stepTemplates: [String] {
        switch self {
        case .study:
            return ["Open your notes for {x} and find where you stopped",
                    "Skim for 5 minutes and mark one key idea",
                    "Write 3 bullet points in your own words",
                    "Try one practice question",
                    "Jot down one question to ask later"]
        case .work:
            return ["Open the file for {x}",
                    "Write the very first line, even a messy one",
                    "Do the smallest next piece",
                    "Tidy up and save",
                    "Write down what comes next"]
        case .chores:
            return ["Grab what you need for {x}",
                    "Do just one corner",
                    "Put away 5 things",
                    "Wipe down one surface",
                    "Take out anything to throw away"]
        case .creative:
            return ["Set out your tools for {x}",
                    "Make a messy 2-minute draft",
                    "Pick one part to improve",
                    "Keep going on that part",
                    "Note one idea for next time"]
        }
    }
}

enum Decoration: String, CaseIterable, Codable, Identifiable {
    case window, rug, yarn, plant, art, lamp, shelf, lights

    var id: String { rawValue }

    static let shopOrder: [Decoration] = [.rug, .yarn, .plant, .art, .lamp, .shelf, .lights, .window]

    var name: String {
        switch self {
        case .window: return "Sunny window"
        case .rug: return "Lavender rug"
        case .yarn: return "Yarn ball"
        case .plant: return "Bamboo pot"
        case .art: return "Fish painting"
        case .lamp: return "Warm floor lamp"
        case .shelf: return "Little bookshelf"
        case .lights: return "String lights"
        }
    }

    var cost: Int {
        switch self {
        case .window: return 0
        case .rug: return 40
        case .yarn: return 30
        case .plant: return 60
        case .art: return 80
        case .lamp: return 90
        case .shelf: return 120
        case .lights: return 150
        }
    }

    var blurb: String {
        switch self {
        case .window: return "Shows the night sky in dark mode."
        case .rug: return "Soft spot for paws."
        case .yarn: return "Strictly for knitting. Probably."
        case .plant: return "Maple's favorite snack, grown at home."
        case .art: return "A little art for the wall."
        case .lamp: return "A glow for late sessions."
        case .shelf: return "Holds every book you finish."
        case .lights: return "Twinkles all day long."
        }
    }
}

/// Optional calm music that plays during focus rounds.
enum FocusMusic: String, CaseIterable, Codable, Identifiable {
    case cozyKeys, rainyWindow, fireplace, oceanWaves

    var id: String { rawValue }

    var name: String {
        switch self {
        case .cozyKeys: return "Cozy keys"
        case .rainyWindow: return "Rainy window"
        case .fireplace: return "Fireplace"
        case .oceanWaves: return "Ocean waves"
        }
    }

    var fileName: String {
        switch self {
        case .cozyKeys: return "cozy-keys"
        case .rainyWindow: return "rainy-window"
        case .fireplace: return "fireplace"
        case .oceanWaves: return "ocean-waves"
        }
    }

    /// Included with Nook Plus.
    var isPlus: Bool { self == .fireplace || self == .oceanWaves }
}

/// The room the companion sits in.
enum RoomTheme: String, CaseIterable, Codable, Identifiable {
    case nook, snowyCabin

    var id: String { rawValue }

    var name: String {
        switch self {
        case .nook: return "Cozy nook"
        case .snowyCabin: return "Snowy cabin"
        }
    }

    var blurb: String {
        switch self {
        case .nook: return "Lavender walls and a sunny window."
        case .snowyCabin: return "Log walls, a crackling fire and snow outside."
        }
    }

    var isPlus: Bool { self == .snowyCabin }
}

/// Something the companion on the cushion can wear.
enum Outfit: String, CaseIterable, Codable, Identifiable {
    case scarf

    var id: String { rawValue }

    var name: String {
        switch self {
        case .scarf: return "Cozy scarf"
        }
    }

    var blurb: String {
        switch self {
        case .scarf: return "A striped knit scarf for chilly study days."
        }
    }

    var isPlus: Bool { true }
}

/// The Nook Plus subscriptions. These must match App Store Connect.
enum PlusPlan: String, CaseIterable {
    case monthly = "com.gabby.maplesnook.nookplus.monthly"
    case yearly = "com.gabby.maplesnook.plus.yearly"

    static var productIDs: [String] { allCases.map(\.rawValue) }
}
