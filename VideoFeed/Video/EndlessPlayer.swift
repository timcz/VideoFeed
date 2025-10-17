//
//  EndlessPlayer.swift
//  VideoFeed
//
//  Created by Timothy Czyrnyj on 2025-10-15.
//

import AVKit

protocol Player: AnyObject {
    func play()
    func pause()
}

class EndlessPlayer: Player {
    let player: AVPlayer
    var observer: Any?
    
    init() {
        let player = AVPlayer()
        player.actionAtItemEnd = .none
        self.player = player
    }
    
    deinit {
        stopObserving()
    }
    
    func loadItem(_ playerItem: AVPlayerItem) {
        stopObserving()
        
        observer = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in
            // Seek exactly to the start
            self?.player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero)
            self?.player.play()
        }
        player.replaceCurrentItem(with: playerItem)
    }
    
    func play() {
        player.play()
    }
    
    func pause() {
        player.pause()
    }
    
    private func stopObserving() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
    }
}

extension AVPlayer: Player {}
