//
//  PlayerViewModel.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 27/11/26.
//


import Foundation
import Combine

final class PlayerViewModel: ObservableObject {
    
    @Published var songs = MusicLibrary.songs
    
    @Published var selectedSongIndex = 0
    
    let audioPlayer = AudioPlayerService()
    
    private var cancellables = Set<AnyCancellable>()
    
    var selectedSong: Song {
        songs[selectedSongIndex]
    }
    
    init() {
        
        // Forward audio service changes to the ViewModel.
        
        audioPlayer.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        
        audioPlayer.onPlaybackCompleted = { [weak self] in
            self?.nextSong()
        }
        
        // Load the first song without autoplay.
        
        if let firstSong = songs.first {
            audioPlayer.load(firstSong)
        }
    }
    
    // MARK: - Select Song
    
    func selectSong(_ song: Song) {
        
        guard let index = songs.firstIndex(of: song) else {
            return
        }
        
        selectedSongIndex = index
        
        audioPlayer.load(song)
        
        audioPlayer.play()
    }
    
    // MARK: - Playback
    
    func togglePlayback() {
        
        if audioPlayer.isPlaying {
            audioPlayer.pause()
        } else {
            audioPlayer.play()
        }
    }
    
    // MARK: - Next
    
    func nextSong() {
        
        guard !songs.isEmpty else { return }
        
        selectedSongIndex = (
            selectedSongIndex + 1
        ) % songs.count
        
        audioPlayer.load(selectedSong)
        
        audioPlayer.play()
    }
    
    // MARK: - Previous
    
    func previousSong() {
        
        guard !songs.isEmpty else { return }
        
        if audioPlayer.currentTime > 3 {
            
            audioPlayer.seek(to: 0)
            
            return
        }
        
        selectedSongIndex = (
            selectedSongIndex - 1 + songs.count
        ) % songs.count
        
        audioPlayer.load(selectedSong)
        
        audioPlayer.play()
    }
    
    // MARK: - Seeking
    
    func seek(to time: Double) {
        audioPlayer.seek(to: time)
    }
}
