//
//  AlbumArtwork.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

import Foundation
import SwiftUI

struct AlbumArtwork: View {
    let index: Int
    let song: Song
    
    private let gradients: [[Color]] = [
        [.purple, .black],
        [.blue, .indigo],
        [.orange, .pink],
        [.cyan, .blue],
        [.pink, .purple]
    ]
    
    private var fallbackGradient: LinearGradient {
        LinearGradient(
            colors: gradients[index % gradients.count],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    
    var body: some View {
        ZStack {
            if !song.artwork.isEmpty,
               let artwork = UIImage(named: song.artwork) {
                
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFill()
                
            } else {
                
                fallbackGradient
                
                Image(systemName: "waveform")
                    .font(.system(size: 45, weight: .light))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}


//struct AlbumArtwork_Previews: PreviewProvider {
//    static var previews: some View{
//        AlbumArtwork(index: 10)
//    }
//}

