//
//  HomeView.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

import SwiftUI

struct HomeView: View {
    
    let songs: [Song]
    let onSelectSong: (Song) -> Void
    var body: some View {
        ScrollView(showsIndicators: false){
            VStack(alignment: .leading, spacing: 28){
                
                //        Header
                HStack{
                    VStack(alignment: .leading, spacing: 5){
                        Text("Welcome to AURA")
                            .font(.caption)
                            .foregroundColor(AuraTheme.accent)
                        Text("Good music.")
                            .font(.largeTitle.bold())
                        Text("Good mood. Good moments.")
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "waveform.circle.fill")
                        .font(.system(size: 42))
                        .foregroundColor(AuraTheme.accent)
                }
                
                //            Feature section
                VStack(alignment: .leading, spacing: 14){
                    Text("Featured for you")
                        .font(.title2.bold())
                    
                    Button{
                        if let song = songs.first {
                            onSelectSong(song)
                        }
                    } label: {
                        
                        ZStack{
                            
                            LinearGradient(
                                colors: [.purple, .black],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            Image(systemName: "waveform")
                                .font(.system(size: 100))
                                .foregroundColor(.white.opacity(0.2))
                                .frame(maxWidth: .infinity,
                                       maxHeight: .infinity,
                                       alignment: .topTrailing)
                                .padding()
                            
                            VStack(alignment: .leading, spacing: 10){
                                Text("AURA PLAyLIST")
                                    .font(.caption.bold())
                                    .tracking(2)
                                Text("Feel Every Beat")
                                    .font(.title.bold())
                                Text("Discover your next favourite sound.")
                                
                                Label("Listen Now", systemImage: "play.fill")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(.white)
                                    .foregroundColor(.black)
                                    .clipShape(Capsule()
                                    )
                            }
                            .padding(22)
                        }
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                    }
                    .buttonStyle(.plain)
                }
                
                //                Recently Play
                VStack(alignment: .leading, spacing: 15){
                    Text("Recently Played")
                        .font(.title2.bold())
                    
                    ForEach(Array(songs.enumerated()), id: \.element.id) {
                        index, song in
                        
                        Button {
                            onSelectSong(song)
                        } label: {
                            HStack(spacing: 14){
                                AlbumArtwork(index: index, song: song)
                                    .frame(width: 62, height: 62)
                                
                                VStack(alignment: .leading, spacing: 5){
                                    
                                    Text(song.title)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Text(song.artist)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "play.circle")
                                    .font(.title2)
                                    .foregroundColor(AuraTheme.accent)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 25)
            .padding(.bottom, 25)
        }
        .background(AuraTheme.background)
        .foregroundColor(.white)
    }
}



struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(songs: [], onSelectSong: { song in
        })
    }
}
