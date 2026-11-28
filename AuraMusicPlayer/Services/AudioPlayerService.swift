//
//  AudioPlayerService.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 27/11/26.
//


import Foundation
import AVFoundation
import Combine

final class AudioPlayerService: ObservableObject {
    
    // MARK: - Audio Engine
    
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    
    private var audioFile: AVAudioFile?
    private var currentSong: Song?
    
    private var playbackTimer: Timer?
    private var hasScheduledSegment = false
    
    private var playbackGeneration = 0
    private var interruptionObserver: NSObjectProtocol?
    
    private let analyzer = AudioAnalyzer()
    private var tapCounter = 0
    
    private var wasPlayingBeforeInterruption = false
    
    var onPlaybackCompleted: (() -> Void)?
    
    // MARK: - Published Properties
    
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var errorMessage: String?
    
    // Audio visualisation data
    @Published var waveform: [Float] =
    Array(repeating: 0, count: 64)
    
    @Published var equalizer: [Float] =
    Array(repeating: 0, count: 24)
    
    @Published var spectrum: [Float] =
    Array(repeating: 0, count: 24)
    
    // MARK: - Initialization
    
    init() {
        
        configureAudioSession()
        configureEngine()
        observeInterruptions()
    }
    
    
    
    deinit {
        
        playbackTimer?.invalidate()
        
        if let observer = interruptionObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        
        playerNode.removeTap(onBus: 0)
    }
    
    // MARK: - Audio Session
    
    private func configureAudioSession() {
        
        do {
            
            let session = AVAudioSession.sharedInstance()
            
            try session.setCategory(
                .playback,
                mode: .default
            )
            
            try session.setActive(true)
            
        } catch {
            
            errorMessage = "Audio session error: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Configure Engine
    
    private func configureEngine() {
        
        engine.attach(playerNode)
        
        engine.connect(
            playerNode,
            to: engine.mainMixerNode,
            format: nil
        )
        
        installAudioTap()
        
        engine.prepare()
    }
    
    // MARK: - Load Song
    
    func load(_ song: Song) {
        
        stop()
        
        do {
            
            guard let url = Bundle.main.url(
                forResource: song.filename,
                withExtension: song.fileExtension
            ) else {
                
                throw NSError(
                    domain: "AURA",
                    code: 404,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "Audio file not found: \(song.filename)"
                    ]
                )
            }
            
            let file = try AVAudioFile(forReading: url)
            
            audioFile = file
            currentSong = song
            
            duration =
            Double(file.length) /
            file.processingFormat.sampleRate
            
            currentTime = 0
            hasScheduledSegment = false
            errorMessage = nil
            
            scheduleAudio(from: 0)
            
        } catch {
            
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Schedule Audio
    
    private func scheduleAudio(from time: Double) {
        
        guard let file = audioFile else { return }
        
        let sampleRate = file.processingFormat.sampleRate
        
        let startFrame = AVAudioFramePosition(
            time * sampleRate
        )
        
        guard startFrame < file.length else { return }
        
        let remainingFrames = file.length - startFrame
        
        let frameCount = AVAudioFrameCount(
            min(remainingFrames, AVAudioFramePosition(UInt32.max))
        )
        
        playbackGeneration += 1
        
        let generation = playbackGeneration
        
        playerNode.scheduleSegment(
            file,
            startingFrame: startFrame,
            frameCount: frameCount,
            at: nil
        ) { [weak self] in
            
            DispatchQueue.main.async {
                
                guard let self = self,
                      self.playbackGeneration == generation else {
                    return
                }
                
                self.handlePlaybackCompletion()
            }
        }
        
        hasScheduledSegment = true
    }
    
    // MARK: - Play
    
    func play() {
        
        guard audioFile != nil else {
            errorMessage = "Please select a song first."
            return
        }
        
        do {
            
            try AVAudioSession.sharedInstance().setActive(true)
            
            if !engine.isRunning {
                try engine.start()
            }
            
            if !hasScheduledSegment {
                scheduleAudio(from: currentTime)
            }
            
            guard !playerNode.isPlaying else { return }
            
            playerNode.play()
            
            isPlaying = true
            
            startPlaybackTimer()
            
        } catch {
            
            errorMessage = "Playback failed: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Pause
    
    func pause() {
        
        playerNode.pause()
        
        isPlaying = false
        
        stopPlaybackTimer()
    }
    
    // MARK: - Stop
    
    func stop() {
        
        stopPlaybackTimer()
        
        playerNode.stop()
        
        playbackGeneration += 1
        
        hasScheduledSegment = false
        
        isPlaying = false
        currentTime = 0
    }
    
    // MARK: - Seek
    
    func seek(to time: Double) {
        
        guard audioFile != nil else { return }
        
        let wasPlaying = isPlaying
        
        let safeTime = min(
            max(time, 0),
            duration
        )
        
        let targetTime = min(
            safeTime,
            max(0, duration - 0.01)
        )
        
        playerNode.stop()
        
        playbackGeneration += 1
        
        hasScheduledSegment = false
        
        currentTime = safeTime
        
        scheduleAudio(from: targetTime)
        
        if wasPlaying {
            play()
        }
    }
    
    // MARK: - Playback Timer
    
    private func startPlaybackTimer() {
        
        stopPlaybackTimer()
        
        playbackTimer = Timer.scheduledTimer(
            withTimeInterval: 0.1,
            repeats: true
        ) { [weak self] _ in
            
            guard let self = self,
                  self.isPlaying else {
                return
            }
            
            self.currentTime = min(
                self.currentTime + 0.1,
                self.duration
            )
        }
    }
    
    private func stopPlaybackTimer() {
        
        playbackTimer?.invalidate()
        playbackTimer = nil
    }
    
    // MARK: - Completion
    
    private func handlePlaybackCompletion() {
        
        guard isPlaying else { return }
        
        isPlaying = false
        
        currentTime = duration
        
        hasScheduledSegment = false
        
        stopPlaybackTimer()
        
        // Notify PlayerViewModel that the song has finished.
        onPlaybackCompleted?()
    }
    
    
    // MARK: - Audio Tap
    
    private func installAudioTap() {
        
        playerNode.installTap(
            onBus: 0,
            bufferSize: 1024,
            format: nil
        ) { [weak self] buffer, _ in
            
            guard let self = self else { return }
            
            // Process actual audio samples
            
            let metrics = self.analyzer.analyze(buffer)
            
            // Limit UI updates to approximately 22 updates/sec
            // for a 1024-frame buffer at 44.1 kHz.
            
            self.tapCounter += 1
            
            guard self.tapCounter % 2 == 0 else {
                return
            }
            
            // Publish prepared values on the main thread.
            
            DispatchQueue.main.async {
                
                self.waveform = metrics.waveform
                
                self.equalizer = metrics.equalizer
                
                self.spectrum = metrics.spectrum
            }
        }
    }
    
    
    // MARK: - Audio Interruptions
    
    private func observeInterruptions() {
        
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            
            guard let self = self,
                  let userInfo = notification.userInfo,
                  let rawType = userInfo[
                    AVAudioSessionInterruptionTypeKey
                  ] as? UInt,
                  let type = AVAudioSession.InterruptionType(
                    rawValue: rawType
                  ) else {
                return
            }
            
            switch type {
                
            case .began:
                
                self.wasPlayingBeforeInterruption = self.isPlaying
                
                self.pause()
                
            case .ended:
                
                let rawOptions = userInfo[
                    AVAudioSessionInterruptionOptionKey
                ] as? UInt ?? 0
                
                let options = AVAudioSession.InterruptionOptions(
                    rawValue: rawOptions
                )
                
                if options.contains(.shouldResume),
                   self.wasPlayingBeforeInterruption {
                    
                    self.play()
                }
                
                self.wasPlayingBeforeInterruption = false
                
            @unknown default:
                break
            }
        }
    }
}
