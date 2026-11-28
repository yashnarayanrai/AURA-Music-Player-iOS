//
//  VisualizerView.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

import SwiftUI

struct VisualizerView: View {
    
    let waveform: [Float]
    let equalizer: [Float]
    let spectrum: [Float]
    
    var body: some View {
        
        ScrollView(showsIndicators: false) {
            
            VStack(alignment: .leading, spacing: 28) {
                
                VStack(alignment: .leading, spacing: 8) {
                    
                    Text("Visualizer")
                        .font(.largeTitle.bold())
                    
                    Text("Live audio analysis")
                        .foregroundColor(.gray)
                }
                
                visualizerCard(title: "Waveform") {
                    
                    WaveformView(values: waveform)
                        .frame(height: 100)
                }
                
                visualizerCard(title: "Equalizer") {
                    
                    AudioBarsView(values: equalizer)
                        .frame(height: 120)
                }
                
                visualizerCard(title: "Frequency Spectrum") {
                    
                    AudioBarsView(values: spectrum)
                        .frame(height: 150)
                }
            }
            .padding(22)
        }
        .background(AuraTheme.background)
        .foregroundColor(.white)
    }
    
    private func visualizerCard<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        
        VStack(alignment: .leading, spacing: 18) {
            
            Text(title)
                .font(.headline)
            
            content()
        }
        .padding(20)
        .background(AuraTheme.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Waveform

struct WaveformView: View {
    
    let values: [Float]
    
    var body: some View {
        
        GeometryReader { geometry in
            
            Path { path in
                
                let center = geometry.size.height / 2
                
                let width = geometry.size.width
                let height = geometry.size.height
                
                guard values.count > 1 else { return }
                
                for index in values.indices {
                    
                    let x = width *
                    CGFloat(index) /
                    CGFloat(values.count - 1)
                    
                    let amplitude = CGFloat(
                        min(max(values[index], 0), 1)
                    )
                    
                    let barHeight = max(
                        2,
                        amplitude * height * 0.85
                    )
                    
                    path.move(
                        to: CGPoint(
                            x: x,
                            y: center - barHeight / 2
                        )
                    )
                    
                    path.addLine(
                        to: CGPoint(
                            x: x,
                            y: center + barHeight / 2
                        )
                    )
                }
            }
            .stroke(
                AuraTheme.accent,
                style: StrokeStyle(
                    lineWidth: 2,
                    lineCap: .round
                )
            )
        }
    }
}

// MARK: - Audio Bars

struct AudioBarsView: View {
    
    let values: [Float]
    
    var body: some View {
        
        HStack(alignment: .bottom, spacing: 5) {
            
            ForEach(values.indices, id: \.self) { index in
                
                let value = CGFloat(
                    min(max(values[index], 0), 1)
                )
                
                RoundedRectangle(cornerRadius: 5)
                    .fill(
                        LinearGradient(
                            colors: [
                                AuraTheme.accent,
                                .blue
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 3,
                        maxHeight: max(3, value * 110)
                    )
            }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .animation(
            .easeOut(duration: 0.08),
            value: values
        )
    }
}
