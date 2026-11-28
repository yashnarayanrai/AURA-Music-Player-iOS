//
//  AudioAnalyzer.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 27/11/26.
//


import Foundation
import AVFoundation
import Accelerate

struct AudioMetrics {
    
    let waveform: [Float]
    let equalizer: [Float]
    let spectrum: [Float]
}

final class AudioAnalyzer {
    
    private let fftSize = 1024
    private let waveformCount = 64
    private let spectrumCount = 24
    private let equalizerCount = 12
    
    private let fftSetup: FFTSetup
    private let log2n: vDSP_Length
    
    private var window: [Float]
    
    init() {
        
        log2n = vDSP_Length(log2(Float(fftSize)))
        
        guard let setup = vDSP_create_fftsetup(
            log2n,
            FFTRadix(kFFTRadix2)
        ) else {
            fatalError("Unable to create FFT setup")
        }
        
        fftSetup = setup
        
        window = Array(
            repeating: 0,
            count: fftSize
        )
        
        vDSP_hann_window(
            &window,
            vDSP_Length(fftSize),
            Int32(vDSP_HANN_NORM)
        )
    }
    
    deinit {
        vDSP_destroy_fftsetup(fftSetup)
    }
    
    // MARK: - Process Audio Buffer
    
    func analyze(_ buffer: AVAudioPCMBuffer) -> AudioMetrics {
        
        guard let channelData = buffer.floatChannelData else {
            
            return emptyMetrics()
        }
        
        let frameCount = min(
            Int(buffer.frameLength),
            fftSize
        )
        
        guard frameCount > 0 else {
            return emptyMetrics()
        }
        
        // Extract audio samples
        
        var samples = [Float](
            repeating: 0,
            count: fftSize
        )
        
        for index in 0..<frameCount {
            samples[index] = channelData[0][index]
        }
        
        // Calculate waveform
        
        let waveform = makeWaveform(
            samples,
            count: frameCount
        )
        
        // Apply Hann window
        
        var windowed = [Float](
            repeating: 0,
            count: fftSize
        )
        
        vDSP_vmul(
            samples,
            1,
            window,
            1,
            &windowed,
            1,
            vDSP_Length(fftSize)
        )
        
        // FFT input preparation
        
        var real = [Float](
            repeating: 0,
            count: fftSize / 2
        )
        
        var imaginary = [Float](
            repeating: 0,
            count: fftSize / 2
        )
        
        var magnitudes = [Float](
            repeating: 0,
            count: fftSize / 2
        )
        
        real.withUnsafeMutableBufferPointer { realPtr in
            
            imaginary.withUnsafeMutableBufferPointer { imaginaryPtr in
                
                guard let realBase = realPtr.baseAddress,
                      let imaginaryBase = imaginaryPtr.baseAddress else {
                    return
                }
                
                var splitComplex = DSPSplitComplex(
                    realp: realBase,
                    imagp: imaginaryBase
                )
                
                windowed.withUnsafeBufferPointer { inputPtr in
                    
                    guard let inputBase = inputPtr.baseAddress else {
                        return
                    }
                    
                    inputBase.withMemoryRebound(
                        to: DSPComplex.self,
                        capacity: fftSize / 2
                    ) { complexInput in
                        
                        vDSP_ctoz(
                            complexInput,
                            2,
                            &splitComplex,
                            1,
                            vDSP_Length(fftSize / 2)
                        )
                    }
                }
                
                // Perform FFT
                
                vDSP_fft_zrip(
                    fftSetup,
                    &splitComplex,
                    1,
                    log2n,
                    FFTDirection(FFT_FORWARD)
                )
                
                // Calculate squared magnitudes
                
                magnitudes.withUnsafeMutableBufferPointer { outputPtr in
                    
                    guard let outputBase = outputPtr.baseAddress else {
                        return
                    }
                    
                    vDSP_zvmags(
                        &splitComplex,
                        1,
                        outputBase,
                        1,
                        vDSP_Length(fftSize / 2)
                    )
                }
            }
        }
        
        // Convert FFT bins into visualisation values
        
        let spectrum = makeFrequencyBands(
            magnitudes,
            bandCount: spectrumCount
        )
        
        let equalizer = makeFrequencyBands(
            magnitudes,
            bandCount: equalizerCount
        )
        
        return AudioMetrics(
            waveform: waveform,
            equalizer: equalizer,
            spectrum: spectrum
        )
    }
    
    // MARK: - Waveform
    
    private func makeWaveform(
        _ samples: [Float],
        count: Int
    ) -> [Float] {
        
        var result = [Float]()
        
        let bucketSize = max(
            1,
            count / waveformCount
        )
        
        for bucket in 0..<waveformCount {
            
            let start = bucket * bucketSize
            let end = min(
                start + bucketSize,
                count
            )
            
            if start >= end {
                result.append(0)
                continue
            }
            
            var peak: Float = 0
            
            for index in start..<end {
                
                peak = max(
                    peak,
                    abs(samples[index])
                )
            }
            
            result.append(min(peak, 1))
        }
        
        return result
    }
    
    // MARK: - Frequency Bands
    
    private func makeFrequencyBands(
        _ magnitudes: [Float],
        bandCount: Int
    ) -> [Float] {
        
        let binCount = magnitudes.count
        
        var values = [Float](
            repeating: 0,
            count: bandCount
        )
        
        for band in 0..<bandCount {
            
            let start = max(
                1,
                band * binCount / bandCount
            )
            
            let end = max(
                start + 1,
                (band + 1) * binCount / bandCount
            )
            
            let safeEnd = min(end, binCount)
            
            let peak = magnitudes[start..<safeEnd].max() ?? 0
            
            values[band] = sqrt(peak)
        }
        
        let maximum = values.max() ?? 0
        
        guard maximum > 0 else {
            return values
        }
        
        return values.map {
            min($0 / maximum, 1)
        }
    }
    
    // MARK: - Empty Metrics
    
    private func emptyMetrics() -> AudioMetrics {
        
        AudioMetrics(
            waveform: Array(repeating: 0, count: waveformCount),
            equalizer: Array(repeating: 0, count: equalizerCount),
            spectrum: Array(repeating: 0, count: spectrumCount)
        )
    }
}
