// Turns a simulator screen recording into an App Store app preview:
// 886 x 1920 portrait, 30 fps, H.264, with a music soundtrack that fades in and out.
//
//   swift -swift-version 5 tools/make_preview.swift raw.mov music.m4a preview.mov <start-seconds> <length-seconds>
import AVFoundation

let args = CommandLine.arguments
guard args.count == 6, let start = Double(args[4]), let length = Double(args[5]) else {
    print("usage: make_preview.swift raw.mov music.m4a out.mov start length")
    exit(1)
}
let input = URL(fileURLWithPath: args[1])
let music = URL(fileURLWithPath: args[2])
let output = URL(fileURLWithPath: args[3])
let target = CGSize(width: 886, height: 1920)
let done = DispatchSemaphore(value: 0)

func seconds(_ s: Double) -> CMTime { CMTime(seconds: s, preferredTimescale: 600) }

Task {
    do {
        let asset = AVURLAsset(url: input)
        guard let video = try await asset.loadTracks(withMediaType: .video).first else { throw NSError(domain: "no video", code: 1) }
        let natural = try await video.load(.naturalSize)
        let range = CMTimeRange(start: seconds(start), duration: seconds(length))

        let composition = AVMutableComposition()
        let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
        try videoTrack.insertTimeRange(range, of: video, at: .zero)

        let song = AVURLAsset(url: music)
        guard let songTrack = try await song.loadTracks(withMediaType: .audio).first else { throw NSError(domain: "no audio", code: 2) }
        let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
        try audioTrack.insertTimeRange(CMTimeRange(start: .zero, duration: seconds(length)), of: songTrack, at: .zero)

        // Scale to fill 886 x 1920 and center (the phone's screen is almost exactly that shape).
        let scale = max(target.width / natural.width, target.height / natural.height)
        let dx = (target.width - natural.width * scale) / 2
        let dy = (target.height - natural.height * scale) / 2
        let layer = AVMutableVideoCompositionLayerInstruction(assetTrack: videoTrack)
        layer.setTransform(CGAffineTransform(scaleX: scale, y: scale).concatenating(CGAffineTransform(translationX: dx, y: dy)), at: .zero)
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: seconds(length))
        instruction.layerInstructions = [layer]
        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = target
        videoComposition.frameDuration = CMTime(value: 1, timescale: 30)
        videoComposition.instructions = [instruction]

        let mix = AVMutableAudioMix()
        let volume = AVMutableAudioMixInputParameters(track: audioTrack)
        volume.setVolumeRamp(fromStartVolume: 0, toEndVolume: 0.8, timeRange: CMTimeRange(start: .zero, duration: seconds(1.5)))
        volume.setVolumeRamp(fromStartVolume: 0.8, toEndVolume: 0, timeRange: CMTimeRange(start: seconds(length - 2), duration: seconds(2)))
        mix.inputParameters = [volume]

        guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            throw NSError(domain: "no export session", code: 3)
        }
        export.videoComposition = videoComposition
        export.audioMix = mix
        export.outputURL = output
        export.outputFileType = .mov
        try? FileManager.default.removeItem(at: output)
        await export.export()
        if export.status == .completed {
            print("done: \(output.path)")
        } else {
            print("failed: \(String(describing: export.error))")
        }
    } catch {
        print("failed: \(error)")
    }
    done.signal()
}
done.wait()
