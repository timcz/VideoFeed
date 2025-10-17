//
//  MediaService.swift
//  VideoFeed
//
//  Created by Timothy Czyrnyj on 2025-10-15.
//

import AVKit
import Combine
import Foundation

@MainActor
final class MediaService: ObservableObject {
    @Published var error: Error?
    @Published var currentItem: AVPlayerItem?
    @Published var nextItem: AVPlayerItem?
    @Published var previousItem: AVPlayerItem?
    @Published var nextItemIsReady: Bool = false
    @Published var previousItemIsReady: Bool = false
    
    private let playlistSource: NetworkPlaylistSource
    private var index = 0
    
    init(playlistSource: NetworkPlaylistSource) {
        self.playlistSource = playlistSource
    }
    
    func advanceToNextItem() {
        guard index + 1 < playlistSource.playlist().count else {
            return
        }
        index += 1
        updateItems()
    }
    func rewindToPrevItem() {
        guard index - 1 >= 0 else {
            return
        }
        index -= 1
        updateItems()
    }
    
    func advanceToPrevItem() {
        guard index - 1 >= 0 else {
            return
        }
        index -= 1
        updateItems()
    }
    private func updateItems() {
        currentItem = AVPlayerItem(url: playlistSource.playlist()[index])
        if index + 1 < playlistSource.playlist().count {
            nextItem = AVPlayerItem(url: playlistSource.playlist()[index + 1])
        } else {
            nextItem = nil
        }
        
        if index - 1 >= 0 {
            previousItem = AVPlayerItem(url: playlistSource.playlist()[index - 1])
        } else {
            previousItem = nil
        }
    }
    
    func loadPlaylist() async {
        do {
            try await playlistSource.fetchPlaylist()
            updateItems()
        } catch {
            self.error = error
        }
    }
}
