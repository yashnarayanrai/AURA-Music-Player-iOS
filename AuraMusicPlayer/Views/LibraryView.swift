//
//  LibraryView.swift
//  AuraMusicPlayer
//
//  Created by Anand Narayan Rai on 26/11/26.
//

import SwiftUI

struct LibraryView: View {
    
    let songs: [Song]
    let onSelectSong: (Song) -> Void
    
    @State private var searchText = ""
    
    private var filteredSongs: [Song] {
        if searchText.isEmpty {
            return songs
        }
        
        return songs.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.artist.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 22) {
            
            Text("Your Library")
                .font(.largeTitle.bold())
                .foregroundColor(.white)
            
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search your music", text: $searchText)
                    .foregroundColor(.white)
            }
            .padding()
            .background(AuraTheme.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            ScrollView(showsIndicators: false) {
                
                VStack(spacing: 18) {
                    
                    ForEach(Array(filteredSongs.enumerated()),
                            id: \.element.id) { index, song in
                        
                        Button {
                            onSelectSong(song)
                        } label: {
                            
                            HStack(spacing: 14) {
                                
                                AlbumArtwork(index: index, song: song)
                                    .frame(width: 65, height: 65)
                                
                                VStack(alignment: .leading, spacing: 5) {
                                    
                                    Text(song.title)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Text(song.artist)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "play.fill")
                                    .foregroundColor(AuraTheme.accent)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(22)
        .background(AuraTheme.background)
    }
}


struct LibraryView_Previews: PreviewProvider {
    static var previews: some View {
        LibraryView(
            songs: [], onSelectSong: { song in
            }
        )
    }
}
