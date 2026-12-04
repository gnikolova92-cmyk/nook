// Turns a simulator recording into a 1080 x 1920 social video (TikTok, Reels, Shorts):
// the phone screen with rounded corners on a lavender background, a caption above it for
// each part, a music bed, an optional chime, and an end card with the app icon.
//
//   swift tools/make_social.swift <raw.mov> <marks.txt> <spec.json> <out.mp4>
//
// marks.txt comes from tools/record_social.sh: "<label> <start> <end>" in seconds of the recording.
// Paths in spec.json are relative to the repository root.
import AppKit
import AVFoundation
import QuartzCore

struct Segment: Decodable {
    let label: String
    let caption: String
    var speed: Double?    // 2 plays twice as fast
    var skip: Double?     // seconds to drop from the start of the mark
    var cut: Double?      // seconds to drop from the end of the mark
}

struct Spec: Decodable {
    let music: String
    var musicVolume: Double?
    var chime: String?
    var chimeAfter: String?   // play the chime when this segment starts
    let segments: [Segment]
    let endTitle: String
    let endSubtitle: String
    let icon: String
}

let args = CommandLine.arguments
guard args.count == 5 else {
    print("usage: make_social.swift raw.mov marks.txt spec.json out.mp4")
    exit(1)
}
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
func repo(_ path: String) -> URL { root.appendingPathComponent(path) }

let raw = URL(fileURLWithPath: args[1])
let spec = try! JSONDecoder().decode(Spec.self, from: Data(contentsOf: URL(fileURLWithPath: args[3])))
let output = URL(fileURLWithPath: args[4])
var marks: [String: (Double, Double)] = [:]
for line in try! String(contentsOfFile: args[2], encoding: .utf8).split(separator: "\n") {
    let p = line.split(separator: " ")
    if p.count == 3, let a = Double(p[1]), let b = Double(p[2]) { marks[String(p[0])] = (a, b) }
}

// Layout, in a 1080 x 1920 frame.
let size = CGSize(width: 1080, height: 1920)
let phoneHeight: CGFloat = 1540
let phoneBottom: CGFloat = 70           // from the bottom edge
let endCardLength = 2.8
let lavender = CGColor(red: 0xEC / 255, green: 0xE6 / 255, blue: 0xF8 / 255, alpha: 1)
let ink = NSColor(red: 0x29 / 255, green: 0x24 / 255, blue: 0x3F / 255, alpha: 1)
let muted = NSColor(red: 0x6B / 255, green: 0x66 / 255, blue: 0x88 / 255, alpha: 1)
let accent = CGColor(red: 0x6B / 255, green: 0x4B / 255, blue: 0xA8 / 255, alpha: 1)

func cm(_ s: Double) -> CMTime { CMTime(seconds: s, preferredTimescale: 600) }

func rounded(_ size: CGFloat, _ weight: NSFont.Weight) -> NSFont {
    let base = NSFont.systemFont(ofSize: size, weight: weight)
    return NSFont(descriptor: base.fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor, size: size) ?? base
}

/// A layer showing centered text, drawn into an image (more reliable in exports than CATextLayer),
/// sized to the text and centered vertically in `area`.
func text(_ string: String, font: NSFont, color: NSColor, in area: CGRect) -> CALayer {
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    style.lineSpacing = font.pointSize * 0.08
    let attributed = NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
    let bounds = attributed.boundingRect(with: CGSize(width: area.width, height: 2000), options: [.usesLineFragmentOrigin])
    let h = ceil(bounds.height) + 8
    let scale: CGFloat = 2
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(area.width * scale), pixelsHigh: Int(h * scale),
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: area.width, height: h)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    attributed.draw(with: NSRect(x: 0, y: 4, width: area.width, height: h - 8), options: [.usesLineFragmentOrigin])
    NSGraphicsContext.restoreGraphicsState()
    let layer = CALayer()
    layer.contents = rep.cgImage
    layer.frame = CGRect(x: area.minX, y: area.midY - h / 2, width: area.width, height: h)
    return layer
}

/// Shows `layer` from `start` for `length` seconds, with short fades.
func show(_ layer: CALayer, from start: Double, for length: Double, fade: Double = 0.2, stay: Bool = false) {
    layer.opacity = 0
    let a = CAKeyframeAnimation(keyPath: "opacity")
    a.values = stay ? [0, 1, 1] : [0, 1, 1, 0]
    let f = min(fade / length, 0.3)
    a.keyTimes = stay ? [0, NSNumber(value: f), 1] : [0, NSNumber(value: f), NSNumber(value: 1 - f), 1]
    a.beginTime = AVCoreAnimationBeginTimeAtZero + start
    a.duration = length
    a.isRemovedOnCompletion = false
    a.fillMode = stay ? .forwards : .removed
    layer.add(a, forKey: "show")
}

let done = DispatchSemaphore(value: 0)
Task {
    do {
        let asset = AVURLAsset(url: raw)
        guard let source = try await asset.loadTracks(withMediaType: .video).first else { throw NSError(domain: "no video", code: 1) }
        let natural = try await source.load(.naturalSize)

        let composition = AVMutableComposition()
        let video = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
        var cursor = 0.0
        var captions: [(String, Double, Double)] = []
        var chimeAt: Double?
        for seg in spec.segments {
            guard let (a, b) = marks[seg.label] else { throw NSError(domain: "missing mark \(seg.label)", code: 2) }
            let start = a + (seg.skip ?? 0)
            let length = (b - (seg.cut ?? 0)) - start
            try video.insertTimeRange(CMTimeRange(start: cm(start), duration: cm(length)), of: source, at: cm(cursor))
            let speed = seg.speed ?? 1
            let out = length / speed
            if speed != 1 {
                video.scaleTimeRange(CMTimeRange(start: cm(cursor), duration: cm(length)), toDuration: cm(out))
            }
            if seg.label == spec.chimeAfter { chimeAt = cursor }
            captions.append((seg.caption, cursor, out))
            cursor += out
        }
        let videoEnd = cursor
        let total = videoEnd + endCardLength
        // Keep the video track running under the end card, so every frame has an instruction.
        video.insertEmptyTimeRange(CMTimeRange(start: video.timeRange.end, duration: CMTimeSubtract(cm(total), video.timeRange.end)))

        // Music for the whole video, fading in and out; an optional chime on top.
        // Keep each asset in a variable: a track can't be inserted once its asset is gone.
        let songAsset = AVURLAsset(url: repo(spec.music))
        let song = try await songAsset.loadTracks(withMediaType: .audio).first!
        let music = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
        try music.insertTimeRange(CMTimeRange(start: .zero, duration: cm(total)), of: song, at: .zero)
        let level = Float(spec.musicVolume ?? 0.8)
        let musicMix = AVMutableAudioMixInputParameters(track: music)
        musicMix.setVolumeRamp(fromStartVolume: 0, toEndVolume: level, timeRange: CMTimeRange(start: .zero, duration: cm(1)))
        musicMix.setVolumeRamp(fromStartVolume: level, toEndVolume: 0, timeRange: CMTimeRange(start: cm(total - 1.5), duration: cm(1.5)))
        var mixes = [musicMix]
        if let chime = spec.chime, let at = chimeAt {
            let chimeAsset = AVURLAsset(url: repo(chime))
            let chimeSource = try await chimeAsset.loadTracks(withMediaType: .audio).first!
            let chimeTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
            let length = try await chimeSource.load(.timeRange).duration
            try chimeTrack.insertTimeRange(CMTimeRange(start: .zero, duration: length), of: chimeSource, at: cm(at))
            let p = AVMutableAudioMixInputParameters(track: chimeTrack)
            p.setVolume(0.9, at: .zero)
            mixes.append(p)
        }
        let mix = AVMutableAudioMix()
        mix.inputParameters = mixes

        // The phone screen, scaled and placed in the lower part of the frame.
        let scale = phoneHeight / natural.height
        let phone = CGRect(x: (size.width - natural.width * scale) / 2, y: phoneBottom,
                           width: natural.width * scale, height: phoneHeight)   // bottom-left origin
        let place = AVMutableVideoCompositionLayerInstruction(assetTrack: video)
        place.setTransform(CGAffineTransform(scaleX: scale, y: scale)
            .concatenating(CGAffineTransform(translationX: phone.minX, y: size.height - phone.maxY)), at: .zero)
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: composition.duration)
        instruction.layerInstructions = [place]
        instruction.backgroundColor = lavender

        // Layers drawn over the video: rounded corners, a border, captions and the end card.
        let parent = CALayer()
        parent.frame = CGRect(origin: .zero, size: size)
        let videoLayer = CALayer()
        videoLayer.frame = parent.frame
        parent.addSublayer(videoLayer)

        let radius: CGFloat = 64
        let corners = CAShapeLayer()
        let cornerPath = CGMutablePath()
        cornerPath.addRect(parent.frame)
        cornerPath.addRoundedRect(in: phone, cornerWidth: radius, cornerHeight: radius)
        corners.path = cornerPath
        corners.fillRule = .evenOdd
        corners.fillColor = lavender
        parent.addSublayer(corners)
        let border = CAShapeLayer()
        border.path = CGPath(roundedRect: phone.insetBy(dx: -4, dy: -4), cornerWidth: radius + 4, cornerHeight: radius + 4, transform: nil)
        border.fillColor = nil
        border.strokeColor = accent
        border.lineWidth = 8
        parent.addSublayer(border)

        let captionArea = CGRect(x: 60, y: phone.maxY + 10, width: size.width - 120, height: size.height - phone.maxY - 30)
        for (caption, start, length) in captions {
            let layer = text(caption, font: rounded(66, .heavy), color: ink, in: captionArea)
            show(layer, from: start, for: length)
            parent.addSublayer(layer)
        }

        let card = CALayer()
        card.frame = parent.frame
        card.backgroundColor = lavender
        if let icon = NSImage(contentsOf: repo(spec.icon))?.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            let iconLayer = CALayer()
            iconLayer.contents = icon
            iconLayer.frame = CGRect(x: (size.width - 380) / 2, y: 1060, width: 380, height: 380)
            iconLayer.cornerRadius = 86
            iconLayer.masksToBounds = true
            card.addSublayer(iconLayer)
        }
        card.addSublayer(text(spec.endTitle, font: rounded(104, .heavy), color: ink,
                              in: CGRect(x: 60, y: 860, width: size.width - 120, height: 160)))
        card.addSublayer(text(spec.endSubtitle, font: rounded(54, .bold), color: muted,
                              in: CGRect(x: 90, y: 620, width: size.width - 180, height: 220)))
        show(card, from: videoEnd, for: endCardLength, fade: 0.35, stay: true)
        parent.addSublayer(card)

        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = size
        videoComposition.frameDuration = CMTime(value: 1, timescale: 30)
        videoComposition.instructions = [instruction]
        videoComposition.animationTool = AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayer: videoLayer, in: parent)

        guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            throw NSError(domain: "no export session", code: 3)
        }
        export.videoComposition = videoComposition
        export.audioMix = mix
        export.outputURL = output
        export.outputFileType = .mp4
        try? FileManager.default.removeItem(at: output)
        await export.export()
        if export.status == .completed {
            print(String(format: "done: %@ (%.1f s)", output.path, total))
        } else {
            print("failed: \(String(describing: export.error))")
        }
    } catch {
        print("failed: \(error)")
    }
    done.signal()
}
done.wait()
