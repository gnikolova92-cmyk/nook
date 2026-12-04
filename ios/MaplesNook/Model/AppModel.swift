import Foundation
import Observation

struct TaskStep: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var done = false
}

struct FocusSession: Codable, Identifiable, Equatable {
    var id = UUID()
    var minutes: Int
    var tag: FocusTag
    var date: Date
}

/// Everything that is saved between launches.
struct SavedState: Codable, Equatable {
    var treats = 60
    var owned: Set<Decoration> = [.window, .rug]
    var hidden: Set<Decoration> = []
    var sessions: [FocusSession] = []
    var task = ""
    var tag: FocusTag = .study
    var minutes = 25
    var steps: [TaskStep] = []
    var introSeen = false
    /// Debug builds only: one minute lasts one second.
    var demoSpeed = false
    /// The friend in the nook; nil means Maple. Optional so older saves still load.
    var chosenCompanion: Companion?
    /// Music during focus rounds; nil means off. Optional so older saves still load.
    var focusMusic: FocusMusic?
    /// True turns off the chimes; nil or false means they play.
    var chimeOff: Bool?
    /// The room theme; nil means the free cozy nook.
    var chosenRoom: RoomTheme?
    /// What Maple is wearing; nil means nothing.
    var chosenOutfit: Outfit?
}

enum RunKind: Equatable {
    case focus, rest
}

/// A focus round or break that is running or paused.
struct ActiveRun: Equatable {
    var kind: RunKind
    var minutes: Int
    var totalSeconds: Double
    var endDate: Date
    var demo: Bool
    var pausedRemaining: Double?
    var drifts = 0

    var isPaused: Bool { pausedRemaining != nil }

    func remaining(at now: Date) -> Double {
        pausedRemaining ?? max(0, endDate.timeIntervalSince(now))
    }
}

struct Reward: Identifiable {
    let id = UUID()
    let minutes: Int
    let bonus: Int
    let found: String
    let drifts: Int
    let tag: FocusTag
    let companion: Companion

    var treats: Int { minutes + bonus }
}

struct DayTotal: Identifiable {
    let id: Date
    let label: String
    let minutes: Int
    let isToday: Bool
}

struct TagTotal: Identifiable {
    var id: FocusTag { tag }
    let tag: FocusTag
    let minutes: Int
}

@MainActor
@Observable
final class AppModel {
    var state: SavedState
    var run: ActiveRun?
    var mode: CompanionMode = .idle
    var speech: String = Companion.maple.lines.idle[0]
    var reward: Reward?
    /// Music muted for the current round only, from the speaker button.
    var musicMuted = false
    /// Shows the Nook Plus paywall.
    var showPlus = false
    var tab: AppTab = .focus
    /// Updated a few times a second while a round runs, so the timer redraws.
    var now: Date = .now

    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var moodReset: Task<Void, Never>?
    private static let storeKey = "maples-nook.state.v1"

    /// UI tests launch the app with `-uiTesting`: fresh state, demo speed, no permission prompt.
    static var isUITesting: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-uiTesting")
        #else
        return false
        #endif
    }

    /// Debug builds launched with `-screenshots` get a lived-in nook for App Store screenshots.
    static var isScreenshotMode: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-screenshots")
        #else
        return false
        #endif
    }

    /// With `-screenshots -screenshotsPlus`: the Snowy cabin, the scarf and Fireplace music.
    static var isScreenshotPlus: Bool {
        #if DEBUG
        return isScreenshotMode && ProcessInfo.processInfo.arguments.contains("-screenshotsPlus")
        #else
        return false
        #endif
    }

    init() {
        // A round never survives a relaunch, so clear any Lock Screen timer left behind.
        FocusLiveActivity.endAll()
        // Greet with the chosen companion's own line, not Maple's.
        defer { speech = companion.lines.idle[0] }
        if Self.isScreenshotMode {
            state = Self.screenshotState()
            return
        }
        if Self.isUITesting {
            UserDefaults.standard.removeObject(forKey: Self.storeKey)
            WidgetSnapshot.clear()
            var fresh = SavedState()
            fresh.demoSpeed = true
            state = fresh
            return
        }
        if let data = UserDefaults.standard.data(forKey: Self.storeKey),
           let saved = try? JSONDecoder().decode(SavedState.self, from: data) {
            state = saved
        } else {
            state = SavedState()
        }
    }

    /// A week of focus, a decorated room and a task broken into steps, for App Store screenshots.
    private static func screenshotState() -> SavedState {
        var s = SavedState()
        s.introSeen = true
        s.demoSpeed = true
        s.treats = 245
        s.owned = Set(Decoration.allCases)
        s.task = "Finish history essay intro"
        s.tag = .study
        s.minutes = 25
        s.focusMusic = .cozyKeys
        if isScreenshotPlus {
            s.chosenRoom = .snowyCabin
            s.chosenOutfit = .scarf
            s.focusMusic = .fireplace
        }
        // `-companion pip` or `-companion miso` puts that friend on the cushion (for social videos).
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-companion"), i + 1 < args.count, let friend = Companion(rawValue: args[i + 1]) {
            s.chosenCompanion = friend == .maple ? nil : friend
        }
        s.steps = FocusTag.study.stepTemplates.map {
            TaskStep(text: $0.replacingOccurrences(of: "{x}", with: "history essay intro"))
        }
        s.steps[0].done = true
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let week: [(Int, Int, FocusTag)] = [(6, 45, .study), (5, 25, .work), (4, 75, .study), (3, 50, .creative),
                                           (2, 30, .chores), (1, 60, .work), (0, 50, .study)]
        for (daysAgo, minutes, tag) in week {
            let day = cal.date(byAdding: .day, value: -daysAgo, to: today)!.addingTimeInterval(10 * 3600)
            s.sessions.append(FocusSession(minutes: minutes, tag: tag, date: day))
        }
        return s
    }

    func save() {
        if Self.isScreenshotMode { return }
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: Self.storeKey)
        }
        refreshWidgets()
    }

    /// Shares today's numbers with the Home Screen and Lock Screen widgets.
    func refreshWidgets() {
        WidgetSync.publish(WidgetSnapshot(generatedAt: .now,
                                          week: weekTotals.map(\.minutes),
                                          todayRounds: todaySessions.count,
                                          streak: streak.days,
                                          treats: state.treats))
    }

    // MARK: - Speech

    func say(_ text: String) { speech = text }

    func chatter() {
        guard run == nil, reward == nil, mode == .idle, state.introSeen else { return }
        say(companion.lines.idle.randomElement()!)
    }

    func finishIntro() {
        state.introSeen = true
        tab = .focus
        if !Self.isUITesting { Notifier.requestPermission() }
        say(companion.lines.idle[0])
    }

    // MARK: - Companions

    var companion: Companion { state.chosenCompanion ?? .maple }
    var room: RoomTheme { state.chosenRoom ?? .nook }
    var outfit: Outfit? { state.chosenOutfit }

    func chooseRoom(_ theme: RoomTheme) {
        state.chosenRoom = theme == .nook ? nil : theme
        if run == nil { flashHappy() }
        say(theme == .snowyCabin ? "Ooh, a fire! So cozy in here." : "Back home in the nook.")
    }

    func wear(_ outfit: Outfit?) {
        state.chosenOutfit = outfit
        if run == nil { flashHappy() }
        say(outfit == nil ? "Feels breezy." : "Warm and snug. Thank you!")
    }

    /// When Nook Plus ends, Plus rooms, music and outfits quietly go back to the free ones.
    func dropPlusContent() {
        if room.isPlus { state.chosenRoom = nil }
        if let track = state.focusMusic, track.isPlus { state.focusMusic = nil }
        if outfit?.isPlus == true { state.chosenOutfit = nil }
    }

    /// Moves a friend into the nook. The caller checks that it's unlocked.
    func choose(_ c: Companion) {
        state.chosenCompanion = c == .maple ? nil : c
        if run == nil { flashHappy() }
        say(c.lines.greet)
    }

    // MARK: - Tasks and steps

    var currentStep: TaskStep? { state.steps.first { !$0.done } }

    func breakIntoSteps() {
        var words = state.task.trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ").map(String.init)
        if let first = words.first, ["finish", "do", "start", "write", "clean", "make"].contains(first.lowercased()) {
            words.removeFirst()
        }
        let subject = words.isEmpty ? "this" : words.joined(separator: " ").lowercased()
        state.steps = state.tag.stepTemplates.map {
            TaskStep(text: $0.replacingOccurrences(of: "{x}", with: subject))
        }
        say("Smaller bites. Just step one for now.")
    }

    func toggleStep(_ id: UUID) {
        guard let i = state.steps.firstIndex(where: { $0.id == id }) else { return }
        state.steps[i].done.toggle()
    }

    func completeCurrentStep() {
        guard let i = state.steps.firstIndex(where: { !$0.done }) else { return }
        state.steps[i].done = true
        if let r = run { FocusLiveActivity.update(liveState(r)) }
        flashHappy()
        say(currentStep == nil ? "Every step done!" : "Nice! Next tiny step.")
    }

    // MARK: - Timer

    var chimeOn: Bool { !(state.chimeOff ?? false) }

    /// The speaker button during a round: mutes or brings back the focus music.
    func toggleRoundMusic() {
        guard let track = state.focusMusic, let r = run, r.kind == .focus else { return }
        if musicMuted {
            musicMuted = false
            if !r.isPaused { Sound.shared.resumeMusic(track) }
        } else {
            musicMuted = true
            Sound.shared.pauseMusic()
        }
    }

    func startFocus() {
        musicMuted = false
        reward = nil
        if state.task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            state.task = "Something small"
        }
        begin(.focus, minutes: state.minutes)
        mode = .focus
        say(companion.lines.focus.randomElement()!)
    }

    func startBreak() {
        reward = nil
        begin(.rest, minutes: 5)
        mode = .rest
        say(companion.lines.rest.randomElement()!)
    }

    private func begin(_ kind: RunKind, minutes: Int) {
        #if DEBUG
        let demo = state.demoSpeed
        #else
        let demo = false
        #endif
        let total = Double(minutes) * (demo ? 1 : 60)
        now = .now
        let newRun = ActiveRun(kind: kind, minutes: minutes, totalSeconds: total,
                               endDate: now.addingTimeInterval(total), demo: demo)
        run = newRun
        Notifier.schedule(kind, after: total, lines: companion.lines, chime: chimeOn)
        if kind == .focus, let track = state.focusMusic, !musicMuted {
            Sound.shared.startMusic(track)
        } else {
            Sound.shared.stopMusic()
        }
        FocusLiveActivity.start(task: state.task, state: liveState(newRun))
        startTicker()
    }

    /// What the Lock Screen timer shows for a round or break.
    private func liveState(_ r: ActiveRun) -> FocusActivityAttributes.ContentState {
        FocusActivityAttributes.ContentState(
            kind: r.kind == .focus ? .focus : .rest,
            endDate: r.endDate,
            totalSeconds: r.totalSeconds,
            pausedRemaining: r.pausedRemaining,
            step: r.kind == .focus ? currentStep?.text : nil
        )
    }

    func togglePause() {
        guard var r = run else { return }
        if let left = r.pausedRemaining {
            r.endDate = Date.now.addingTimeInterval(left)
            r.pausedRemaining = nil
            run = r
            mode = r.kind == .focus ? .focus : .rest
            say("Okay, back to it.")
            Notifier.schedule(r.kind, after: left, lines: companion.lines, chime: chimeOn)
            if r.kind == .focus, let track = state.focusMusic, !musicMuted { Sound.shared.resumeMusic(track) }
        } else {
            r.pausedRemaining = r.remaining(at: .now)
            run = r
            mode = .idle
            say("Paused. I'll wait right here.")
            Notifier.cancel()
            Sound.shared.pauseMusic()
        }
        FocusLiveActivity.update(liveState(r))
    }

    func drifted() {
        guard run != nil else { return }
        run?.drifts += 1
        let step = currentStep?.text.lowercased() ?? "the next thing"
        say(companion.lines.drift.randomElement()!.replacingOccurrences(of: "{s}", with: step))
    }

    func endEarly() {
        stop()
        mode = .idle
        say("That's fine. Every minute counted.")
    }

    /// Called by the ticker and whenever the app comes back to the foreground.
    func tick() {
        now = .now
        guard let r = run, !r.isPaused, r.remaining(at: now) <= 0 else { return }
        finish(r)
    }

    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(250))
                self?.tick()
            }
        }
    }

    private func stop() {
        run = nil
        ticker?.cancel()
        ticker = nil
        Notifier.cancel()
        FocusLiveActivity.endAll()
        Sound.shared.stopMusic()
    }

    private func finish(_ r: ActiveRun) {
        stop()
        switch r.kind {
        case .rest:
            mode = .idle
            if chimeOn { Sound.shared.playChime("break-done") }
            say("Break's over. Ready when you are.")
        case .focus:
            let bonus = Int.random(in: 3...8)
            state.treats += r.minutes + bonus
            state.sessions.append(FocusSession(minutes: r.minutes, tag: state.tag, date: .now))
            reward = Reward(minutes: r.minutes, bonus: bonus, found: companion.lines.finds.randomElement()!,
                            drifts: r.drifts, tag: state.tag, companion: companion)
            flashHappy(for: 2.4)
            if chimeOn { Sound.shared.playChime("round-done") }
            say(companion.lines.happy.randomElement()!)
        }
    }

    /// Maple hops for a moment, then goes back to whatever fits the current state.
    private func flashHappy(for seconds: Double = 1.4) {
        mode = .happy
        moodReset?.cancel()
        moodReset = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, !Task.isCancelled, self.mode == .happy else { return }
            if let r = self.run, !r.isPaused {
                self.mode = r.kind == .focus ? .focus : .rest
            } else {
                self.mode = .idle
            }
        }
    }

    // MARK: - Room

    func isShown(_ d: Decoration) -> Bool { state.owned.contains(d) && !state.hidden.contains(d) }

    var shownDecorations: Set<Decoration> { Set(Decoration.allCases.filter(isShown)) }

    func buy(_ d: Decoration) {
        guard !state.owned.contains(d), state.treats >= d.cost else { return }
        state.treats -= d.cost
        state.owned.insert(d)
        state.hidden.remove(d)
        if run == nil { flashHappy() }
        say("Ooh, a \(d.name.lowercased())! It's perfect.")
    }

    func toggleShown(_ d: Decoration) {
        if state.hidden.contains(d) { state.hidden.remove(d) } else { state.hidden.insert(d) }
    }

    // MARK: - Journey

    var todaySessions: [FocusSession] {
        state.sessions.filter { Calendar.current.isDateInToday($0.date) }
    }

    var todayMinutes: Int { todaySessions.reduce(0) { $0 + $1.minutes } }

    var weekTotals: [DayTotal] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return (0..<7).reversed().map { back in
            let day = cal.date(byAdding: .day, value: -back, to: today)!
            let minutes = state.sessions
                .filter { cal.isDate($0.date, inSameDayAs: day) }
                .reduce(0) { $0 + $1.minutes }
            return DayTotal(id: day, label: back == 0 ? "Today" : formatter.string(from: day),
                            minutes: minutes, isToday: back == 0)
        }
    }

    var tagTotals: [TagTotal] {
        FocusTag.allCases.map { tag in
            TagTotal(tag: tag, minutes: state.sessions.filter { $0.tag == tag }.reduce(0) { $0 + $1.minutes })
        }
    }

    /// Days in a row with at least one round. Today not done yet doesn't break it,
    /// and one missed day is forgiven by a "cozy pass".
    /// TODO: limit the cozy pass to one per calendar week.
    var streak: (days: Int, passUsed: Bool) {
        let cal = Calendar.current
        let days = Set(state.sessions.map { cal.startOfDay(for: $0.date) })
        var day = cal.startOfDay(for: .now)
        if !days.contains(day) { day = cal.date(byAdding: .day, value: -1, to: day)! }
        var count = 0
        var passDay: Date?
        while true {
            if days.contains(day) {
                count += 1
            } else if passDay == nil && count > 0 {
                passDay = day
            } else {
                break
            }
            day = cal.date(byAdding: .day, value: -1, to: day)!
        }
        // A pass that only covered the gap right before the streak ended didn't help.
        if let p = passDay, p == cal.date(byAdding: .day, value: 1, to: day) { passDay = nil }
        return (count, passDay != nil)
    }
}
