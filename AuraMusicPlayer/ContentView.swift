//
//  ContentView.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

import SwiftUI

enum AppTab: String, CaseIterable {
    
    case home = "Home"
    case player = "Player"
    case library = "Library"
    case visualizer = "Visual"
    
    var icon: String {
        
        switch self {
            
        case .home:
            return "house.fill"
            
        case .player:
            return "play.circle.fill"
            
        case .library:
            return "music.note.list"
            
        case .visualizer:
            return "waveform"
        }
    }
}

struct ContentView: View {
    
    @StateObject private var viewModel = PlayerViewModel()
    
    @State private var selectedTab: AppTab = .home
    
    var body: some View {
        
        VStack(spacing: 0) {
            
            // Main screens
            
            Group {
                
                switch selectedTab {
                    
                case .home:
                    
                    HomeView(songs: viewModel.songs) { song in
                        
                        viewModel.selectSong(song)
                        
                        selectedTab = .player
                    }
                    
                case .player:
                    
                    PlayerView(
                        song: viewModel.selectedSong,
                        songIndex: viewModel.selectedSongIndex,
                        isPlaying: viewModel.audioPlayer.isPlaying,
                        currentTime: viewModel.audioPlayer.currentTime,
                        duration: viewModel.audioPlayer.duration,
                        onPlayPause: {
                            viewModel.togglePlayback()
                        },
                        onNext: {
                            viewModel.nextSong()
                        },
                        onPrevious: {
                            viewModel.previousSong()
                        },
                        onSeek: { time in
                            viewModel.seek(to: time)
                        },
                        waveform: viewModel.audioPlayer.waveform
                    )
                    
                case .library:
                    
                    LibraryView(songs: viewModel.songs) { song in
                        
                        viewModel.selectSong(song)
                        
                        selectedTab = .player
                    }
                    
                case .visualizer:
                    
                    VisualizerView(
                        waveform: viewModel.audioPlayer.waveform,
                        equalizer: viewModel.audioPlayer.equalizer,
                        spectrum: viewModel.audioPlayer.spectrum
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Mini player
            
            if selectedTab != .player {
                
                HStack(spacing: 12) {
                    
                    Button {
                        selectedTab = .player
                    } label: {
                        
                        HStack(spacing: 12) {
                            
                            AlbumArtwork(
                                index: viewModel.selectedSongIndex, song: viewModel.selectedSong
                            )
                            .frame(width: 45, height: 45)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                
                                Text(viewModel.selectedSong.title)
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                
                                Text(viewModel.selectedSong.artist)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        viewModel.togglePlayback()
                    } label: {
                        
                        Image(
                            systemName:
                                viewModel.audioPlayer.isPlaying
                            ? "pause.fill"
                            : "play.fill"
                        )
                        .foregroundColor(.white)
                        .font(.title3)
                    }
                }
                .padding(12)
                .background(AuraTheme.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 12)
            }
            
            // Bottom navigation
            
            HStack {
                
                ForEach(AppTab.allCases, id: \.self) { tab in
                    
                    Button {
                        
                        selectedTab = tab
                        
                    } label: {
                        
                        VStack(spacing: 6) {
                            
                            Image(systemName: tab.icon)
                                .font(.system(size: 20))
                            
                            Text(tab.rawValue)
                                .font(.caption2)
                        }
                        .foregroundColor(
                            selectedTab == tab
                            ? AuraTheme.accent
                            : .gray
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                }
            }
            .background(AuraTheme.secondaryBackground)
        }
        .background(AuraTheme.background)
        .preferredColorScheme(.dark)
        
        // Error presentation
        
        .alert(
            "Audio Error",
            isPresented: Binding(
                get: {
                    viewModel.audioPlayer.errorMessage != nil
                },
                set: { presented in
                    if !presented {
                        viewModel.audioPlayer.errorMessage = nil
                    }
                }
            )
        ) {
            
            Button("OK", role: .cancel) {
                viewModel.audioPlayer.errorMessage = nil
            }
            
        } message: {
            
            Text(
                viewModel.audioPlayer.errorMessage ?? "Unknown error"
            )
        }
    }
}



struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
