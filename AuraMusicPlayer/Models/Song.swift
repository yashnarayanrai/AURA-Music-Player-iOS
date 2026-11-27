//
//  Song.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

import Foundation

struct Song: Identifiable, Hashable {
    let id: UUID
    let title: String
    let artist: String
    let album: String
    let artwork: String
    
    let filename: String
    let fileExtension: String
    let duration: TimeInterval
    
    init(
        id: UUID = UUID(),
        title: String,
        artist: String,
        album: String,
        artwork: String,
        filename: String,
        fileExtension: String = "mp3",
        duration: TimeInterval
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.artwork = artwork
        self.filename = filename
        self.fileExtension = fileExtension
        self.duration = duration
    }
}
