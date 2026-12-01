import Foundation

/// Maple comes with the app. Pip and Miso are friends you buy once to unlock.
enum Companion: String, CaseIterable, Codable, Identifiable {
    case maple, pip, miso

    var id: String { rawValue }

    var name: String {
        switch self {
        case .maple: return "Maple"
        case .pip: return "Pip"
        case .miso: return "Miso"
        }
    }

    var kind: String {
        switch self {
        case .maple: return "red panda"
        case .pip: return "hedgehog"
        case .miso: return "cat"
        }
    }

    var blurb: String {
        switch self {
        case .maple: return "Your main companion. Tail wrap while you focus, bamboo on breaks."
        case .pip: return "Shy and gentle. A calm friend for quiet days."
        case .miso: return "A classic cuddly cat who loves the cushion."
        }
    }

    /// The App Store product that unlocks this friend. Maple is free.
    /// These must match the in-app purchases you create in App Store Connect.
    var productID: String? {
        switch self {
        case .maple: return nil
        case .pip: return "com.example.maplesnook.pip"
        case .miso: return "com.example.maplesnook.miso"
        }
    }

    static func withProductID(_ id: String) -> Companion? {
        allCases.first { $0.productID == id }
    }

    var lines: CompanionLines {
        switch self {
        case .maple: return .maple
        case .pip: return .pip
        case .miso: return .miso
        }
    }
}

/// Everything a companion says. Kept in one place so each voice stays consistent.
struct CompanionLines {
    let greet: String
    let idle: [String]
    let focus: [String]
    let rest: [String]
    let happy: [String]
    /// `{s}` is replaced with the current step.
    let drift: [String]
    let finds: [String]
    let roundDone: String
    let breakDone: String

    static let maple = CompanionLines(
        greet: "Hi again! Ready to focus?",
        idle: ["Hi, I'm Maple. Pick one small thing and I'll sit with you.",
               "My tail is extra fluffy today. Ready when you are.",
               "Red pandas are experts at sitting still. Let me help.",
               "One tiny step. I'll keep the cushion warm."],
        focus: ["Tail wrapped, book open. We've got this.",
                "Just this step. I'm right here.",
                "Quiet paws, busy brains."],
        rest: ["Bamboo break! Stretch and sip some water.",
               "Munch munch... you rest too."],
        happy: ["You did it! Happy tail wiggles!",
                "Look at us go!",
                "That was a good one. Bamboo for everyone."],
        drift: ["Wandered off? I do that all the time. Back to: {s}",
                "Welcome back! I kept your spot warm.",
                "No harm done. Next tiny thing: {s}"],
        finds: ["Maple found a crunchy bamboo leaf.",
                "Maple found a ripe berry.",
                "Maple found a smooth acorn."],
        roundDone: "Maple is doing happy hops. Come collect your treats.",
        breakDone: "Maple is ready when you are."
    )

    static let pip = CompanionLines(
        greet: "Hi, I'm Pip! Thanks for having me in the nook.",
        idle: ["Hi, I'm Pip. One small thing, together?",
               "I found a cozy spot. Ready when you are.",
               "Little steps are my favorite kind."],
        focus: ["Quiet and steady. I'm reading too.",
                "Just this step. I'm right here.",
                "Tiny paws, big focus."],
        rest: ["Nap time. Curl up and rest a bit.",
               "Zzz... take a breather too."],
        happy: ["You did it! Happy hedgehog wiggles!",
                "Look at us go!",
                "That was a good one. Berries for everyone."],
        drift: ["Drifted off? That's okay. Back to: {s}",
                "Welcome back! I saved your spot.",
                "No rush. Next tiny thing: {s}"],
        finds: ["Pip found a ripe blackberry.",
                "Pip found a soft leaf for the bed.",
                "Pip found a tiny mushroom."],
        roundDone: "Pip is doing a happy wiggle. Come collect your treats.",
        breakDone: "Pip is awake and ready when you are."
    )

    static let miso = CompanionLines(
        greet: "Hi, I'm Miso! Maple said I could stay.",
        idle: ["Hi, I'm Miso. Pick one thing and I'll purr along.",
               "The cushion is warm. Ready when you are.",
               "Cats are experts at focus. Watch me."],
        focus: ["Purring quietly. We've got this.",
                "Just this step. I'm right here.",
                "Tail still, mind busy."],
        rest: ["Cat nap! You rest too.",
               "Zzz... stretch a little."],
        happy: ["You did it! Happy purrs!",
                "Look at us go!",
                "That was a good one. Fish for everyone."],
        drift: ["Chasing something shiny? Me too. Back to: {s}",
                "Welcome back! I kept the cushion warm.",
                "No harm done. Next tiny thing: {s}"],
        finds: ["Miso found a shiny button under the cushion.",
                "Miso found a lost feather.",
                "Miso found a tiny paper star."],
        roundDone: "Miso is purring loudly. Come collect your treats.",
        breakDone: "Miso stretched and is ready when you are."
    )
}
