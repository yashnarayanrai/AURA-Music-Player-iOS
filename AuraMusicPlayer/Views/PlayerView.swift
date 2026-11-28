//
//  PlayerView.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

//import SwiftUI
//
//struct PlayerView: View {
//
//    let song: Song
//    let songIndex: Int
//
//
//    var body: some View {
//        VStack(spacing: 28){
//            HStack{
//                Text("NOW PLAYING")
//                    .font(.caption.bold())
//                    .tracking(2)
//                    .foregroundColor(AuraTheme.accent)
//
//                Spacer()
//
//                Image(systemName: "ellipsis")
//                    .foregroundColor(.white)
//            }
//
//            AlbumArtwork(index: songIndex)
//                .frame(maxWidth: 310)
//                .shadow(color: AuraTheme.accent.opacity(0.3),
//                radius: 25)
//        }
//        .padding(25)
//        .background(AuraTheme.background)
//        .foregroundColor(.white)
//    }
//}


import SwiftUI

struct PlayerView: View {

    let song: Song
    let songIndex: Int

    let isPlaying: Bool
    let currentTime: Double
    let duration: Double

    let onPlayPause: () -> Void
    let onNext: () -> Void
    let onPrevious: () -> Void
    let onSeek: (Double) -> Void
    
    let waveform: [Float]
    
    @State private var sliderValue: Double = 0
    @State private var isDraggingSlider = false

    var body: some View {

        VStack(spacing: 28) {

            HStack {

                Text("NOW PLAYING")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundColor(AuraTheme.accent)

                Spacer()

                Image(systemName: "waveform")
                    .foregroundColor(AuraTheme.accent)
            }

            Spacer()

            AlbumArtwork(index: songIndex, song: song)
                .frame(maxWidth: 310)
                .shadow(
                    color: AuraTheme.accent.opacity(0.3),
                    radius: 25
                )
                .scaleEffect(isPlaying ? 1.03 : 1.0)
                    .animation(
                        .easeInOut(duration: 0.6)
                            .repeatForever(autoreverses: true),
                        value: isPlaying
                    )
                    .animation(
                        .easeInOut(duration: 0.35),
                        value: song.id
                    )

            VStack(spacing: 8) {

                Text(song.title)
                    .font(.title.bold())
                    .lineLimit(1)

                Text(song.artist)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            WaveformView(values: waveform)
                .frame(height: 55)
                .padding(.vertical, 12)
            
            // Real audio progress

            VStack(spacing: 8) {

                Slider(
                    value: $sliderValue,
                    in: 0...max(duration, 0.01),
                    onEditingChanged: { editing in

                        isDraggingSlider = editing

                        if !editing {
                            onSeek(sliderValue)
                        }
                    }
                )
                .tint(AuraTheme.accent)
                .onChange(of: currentTime) { newValue in

                    if !isDraggingSlider {
                        sliderValue = newValue
                    }
                }
                .onAppear {
                    sliderValue = currentTime
                }

                HStack {

                    Text(timeString(currentTime))

                    Spacer()

                    Text(timeString(duration))
                }
                .font(.caption)
                .foregroundColor(.gray)
            }

            // Playback controls

            HStack(spacing: 35) {

                Button(action: onPrevious) {

                    Image(systemName: "backward.end.fill")
                        .font(.title2)
                }

                Button(action: onPlayPause) {

                    Image(
                        systemName: isPlaying
                        ? "pause.circle.fill"
                        : "play.circle.fill"
                    )
                    .font(.system(size: 70))
                    .foregroundColor(AuraTheme.accent)
                }

                Button(action: onNext) {

                    Image(systemName: "forward.end.fill")
                        .font(.title2)
                }
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(25)
        .foregroundColor(.white)
        .background(AuraTheme.background)
    }

    private func timeString(_ time: Double) -> String {

        let seconds = Int(time)

        return String(
            format: "%d:%02d",
            seconds / 60,
            seconds % 60
        )
    }
}


//struct PlayerView_Previews: PreviewProvider {
//    static var previews: some View {
//        PlayerView(
//            song: Song(
//                            id: UUID(),
//                            title: "Sample Title",
//                            artist: "Sample Artist",
//                            album: "Sample Album",
//                            artwork: "sample_artwork",
//                            filename: "sample_audio.mp3",
//                            duration: 180.0
//                        ),
//                        songIndex: 5,
//                        isPlaying: .constant(true),
//                        currentTime: .constant(45.0),
//                        onNext: {},
//                        onPrevious: {})
//    }
//}
