import AVFoundation

class SoundManager: ObservableObject {
    static let shared = SoundManager()
    private var audioPlayer: AVAudioPlayer?
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var isPlaying = false

    private init() {}

    func playAmbientChime() {
        guard !isPlaying else { return }
        isPlaying = true

        // Generate synthesized bell chime audio (F# Major pentatonic)
        // Same chord structure as Android version
        let sampleRate: Double = 22050
        let duration: Double = 2.5
        let totalSamples = Int(sampleRate * duration)

        let notes: [(freq: Double, startTime: Double, noteDuration: Double, volume: Double)] = [
            // Deep warm underlying root chord
            (185.00, 0.0, 2.5, 0.14),   // F#3
            (277.18, 0.1, 2.4, 0.12),   // C#4
            // High-pitched crystal clear bells ascending rapidly
            (466.16, 0.0, 1.8, 0.22),   // A#4
            (554.37, 0.12, 1.7, 0.22),  // C#5
            (622.25, 0.24, 1.6, 0.20),  // D#5
            (739.99, 0.36, 1.5, 0.20),  // F#5
            (932.33, 0.48, 1.4, 0.18),  // A#5
            (1108.73, 0.60, 1.3, 0.15)  // C#6
        ]

        // Create audio buffer
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
        guard let format = format else { return }

        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(totalSamples))!
        guard let data = buffer.floatChannelData?[0] else { return }

        // Synthesize samples
        for i in 0..<totalSamples {
            let time = Double(i) / sampleRate
            var sampleVal: Double = 0

            for note in notes {
                if time >= note.startTime && time < note.startTime + note.noteDuration {
                    let noteTime = time - note.startTime

                    // Fundamental sine wave
                    let fund = sin(2.0 * .pi * note.freq * noteTime)
                    // Soft bell-like 2nd harmonic
                    let oct = sin(4.0 * .pi * note.freq * noteTime) * 0.3
                    let combinedWave = fund + oct

                    // Envelope: rapid soft attack, exponential ring-out decay
                    let attack = 0.050
                    let envelope: Double
                    if noteTime < attack {
                        envelope = noteTime / attack
                    } else {
                        let decayTime = noteTime - attack
                        envelope = exp(-decayTime * (4.5 / note.noteDuration))
                    }

                    sampleVal += combinedWave * envelope * note.volume
                }
            }

            // Final master fade-out
            if time > 1.8 {
                let fadeFactor = (2.5 - time) / 0.7
                sampleVal *= max(0, min(1, fadeFactor))
            }

            data[i] = Float(max(-1.0, min(1.0, sampleVal)))
        }

        buffer.frameLength = AVAudioFrameCount(totalSamples)

        // Play using AVAudioEngine
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()
        audioEngine?.attach(playerNode!)
        audioEngine?.connect(playerNode!, to: audioEngine!.mainMixerNode, format: format)

        do {
            try audioEngine?.start()
            playerNode?.scheduleBuffer(buffer, at: nil, completionHandler: { [weak self] in
                self?.isPlaying = false
            })
            playerNode?.play()
        } catch {
            print("Audio playback error: \(error.localizedDescription)")
            isPlaying = false
        }
    }

    func stopAmbientChime() {
        isPlaying = false
        playerNode?.stop()
        audioEngine?.stop()
        playerNode = nil
        audioEngine = nil
    }
}
