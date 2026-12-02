import AVFoundation
import Foundation

/// Chimes and focus music. Everything mixes with whatever else is playing on the phone,
/// so turning on focus music never stops someone's own playlist.
@MainActor
final class Sound {
    static let shared = Sound()

    /// How loud focus music plays, before the phone's own volume.
    private let musicVolume: Float = 0.6

    private var chimePlayer: AVAudioPlayer?
    private let engine = AVAudioEngine()
    private let musicNode = AVAudioPlayerNode()
    private var scheduledTrack: FocusMusic?
    private var fadeTask: Task<Void, Never>?
    private var previewTask: Task<Void, Never>?
    /// True while music should be heard; used to recover after calls or headphone changes.
    private var wantsMusic = false

    private init() {
        engine.attach(musicNode)
        let center = NotificationCenter.default
        center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { note in
            let ended = (note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt)
                .flatMap(AVAudioSession.InterruptionType.init(rawValue:)) == .ended
            if ended { Task { @MainActor in Sound.shared.recover() } }
        }
        center.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { _ in
            Task { @MainActor in Sound.shared.recover() }
        }
    }

    var isMusicPlaying: Bool { wantsMusic }

    // MARK: Chimes

    /// Plays a chime file from the app bundle, e.g. "round-done". Respects the silent switch
    /// unless focus music is playing.
    func playChime(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return }
        if !wantsMusic { setSession(forMusic: false) }
        chimePlayer = try? AVAudioPlayer(contentsOf: url)
        chimePlayer?.volume = 0.9
        chimePlayer?.play()
    }

    // MARK: Focus music

    func startMusic(_ track: FocusMusic) {
        previewTask?.cancel()
        wantsMusic = true
        setSession(forMusic: true)
        if scheduledTrack != track {
            guard schedule(track) else { wantsMusic = false; return }
        }
        startEngineIfNeeded()
        musicNode.play()
        fade(to: musicVolume, over: 2.0)
    }

    /// Plays a few seconds of a track so people can hear it while choosing.
    func preview(_ track: FocusMusic) {
        startMusic(track)
        previewTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            self?.stopMusic()
        }
    }

    func pauseMusic() {
        wantsMusic = false
        fade(to: 0, over: 0.6) { [weak self] in self?.musicNode.pause() }
    }

    func resumeMusic(_ track: FocusMusic) {
        if scheduledTrack == track, engine.isRunning {
            wantsMusic = true
            setSession(forMusic: true)
            musicNode.play()
            fade(to: musicVolume, over: 1.0)
        } else {
            startMusic(track)
        }
    }

    func stopMusic() {
        previewTask?.cancel()
        guard wantsMusic || musicNode.isPlaying else { return }
        wantsMusic = false
        fade(to: 0, over: 1.5) { [weak self] in
            guard let self else { return }
            self.musicNode.stop()
            self.scheduledTrack = nil
            self.engine.pause()
            self.setSession(forMusic: false)
        }
    }

    // MARK: Private

    private func schedule(_ track: FocusMusic) -> Bool {
        guard let url = Bundle.main.url(forResource: track.fileName, withExtension: "m4a"),
              let file = try? AVAudioFile(forReading: url),
              let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                            frameCapacity: AVAudioFrameCount(file.length)),
              (try? file.read(into: buffer)) != nil else { return false }
        musicNode.stop()
        engine.disconnectNodeOutput(musicNode)
        engine.connect(musicNode, to: engine.mainMixerNode, format: buffer.format)
        musicNode.scheduleBuffer(buffer, at: nil, options: .loops)
        musicNode.volume = 0
        scheduledTrack = track
        return true
    }

    private func startEngineIfNeeded() {
        guard !engine.isRunning else { return }
        engine.prepare()
        try? engine.start()
    }

    /// Music keeps playing with the phone locked; a chime on its own follows the silent switch.
    private func setSession(forMusic: Bool) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(forMusic ? .playback : .ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func recover() {
        guard wantsMusic, let track = scheduledTrack else { return }
        setSession(forMusic: true)
        if !engine.isRunning {
            scheduledTrack = nil
            startMusic(track)
        } else if !musicNode.isPlaying {
            musicNode.play()
        }
    }

    private func fade(to target: Float, over seconds: Double, then done: (() -> Void)? = nil) {
        fadeTask?.cancel()
        let start = musicNode.volume
        let steps = max(Int(seconds * 30), 1)
        fadeTask = Task { [weak self] in
            for step in 1...steps {
                try? await Task.sleep(for: .milliseconds(33))
                guard let self, !Task.isCancelled else { return }
                self.musicNode.volume = start + (target - start) * Float(step) / Float(steps)
            }
            if !Task.isCancelled { done?() }
        }
    }
}
