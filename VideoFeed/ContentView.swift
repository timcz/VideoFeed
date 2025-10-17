//
//  ContentView.swift
//  VideoFeed
//
//  Created by Timothy Czyrnyj on 2025-10-15.
//

import AVKit
import SwiftUI

struct ContentView: View {
    @State var viewStates: [Carousel.ViewState] = [.current, .next, .previous]
    @State var canAdvance: Bool = true
    @State var canRewind: Bool = false
    @State var manifestLoaded: Bool = false
    @State private var players = [EndlessPlayer(), EndlessPlayer(), EndlessPlayer()]
    @StateObject var mediaService: MediaService = MediaService(playlistSource: NetworkPlaylistSource())
    
    var isLoaded: Bool {
        manifestLoaded && mediaService.error == nil
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if !isLoaded {
                loadingView
            }
            
            mediaView
            
            messageView
        }
    }
    
    var loadingView: some View {
        ZStack {
            Color.cyan.frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack {
                if let error = mediaService.error {
                    Text("Error loading media: \(error.localizedDescription)")
                } else {
                    Text("Loading manifest...").font(.largeTitle)
                    ProgressView()
                }
            }
        }
        .ignoresSafeArea()
        .zIndex(1000)
        .transition(.opacity)
    }

    var mediaView: some View {
        Carousel(viewStates: $viewStates, canAdvance: canAdvance, canRewind: canRewind) {
            ZStack(alignment: .bottom) {
                VideoPlayerView(player: players[0].player)
                Text("View 0")
                    .foregroundStyle(.white)
                    .font(.title)
                    .padding(.bottom, 16)
            }
        } content1: {
            ZStack(alignment: .bottom) {
                VideoPlayerView(player: players[1].player)
                Text("View 1")
                    .foregroundStyle(.white)
                    .font(.title)
                    .padding(.bottom, 16)
            }
        } content2: {
            ZStack(alignment: .bottom) {
                VideoPlayerView(player: players[2].player)
                Text("View 2")
                    .foregroundStyle(.white)
                    .font(.title)
                    .padding(.bottom, 16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task() {
            await mediaService.loadPlaylist()
            try? await Task.sleep(for: .seconds(1))
            withAnimation(.easeInOut) {
                manifestLoaded = true
            }
            
            guard let current = mediaService.currentItem else { return }
            players[0].loadItem(current)
            
            guard let next = mediaService.nextItem else { return }
            players[1].loadItem(next)
            
            players[0].play()
        }
        .onChange(of: viewStates) { oldValue, newValue in
            guard let cur = newValue.firstIndex(of: .current),
                  let prev = newValue.firstIndex(of: .previous),
                  let next = newValue.firstIndex(of: .next),
                  let lastCur = oldValue.firstIndex(of: .current)
            else { return }
            players[prev].pause()
            players[next].pause()
            
            // If we moved back, then old next should be new previous
            if newValue[lastCur] == .next {
                mediaService.advanceToPrevItem()
                if
                    let lastNext = oldValue.firstIndex(where: { $0 == .next }),
                    let newItem = mediaService.previousItem {
                    players[lastNext].loadItem(newItem)
                }
            } else { // We've moved forward, old prev is new next
                mediaService.advanceToNextItem()
                if
                    let lastPrev = oldValue.firstIndex(where: { $0 == .previous }),
                    let newItem = mediaService.nextItem {
                    players[lastPrev].loadItem(newItem)
                }
            }
            canAdvance = mediaService.nextItem != nil
            canRewind = mediaService.previousItem != nil
            players[cur].player.play()
        }
    }
    var messageView: some View {
        MessageView()
            .background(Color.clear)
    }
}

#Preview {
    ContentView()
}
