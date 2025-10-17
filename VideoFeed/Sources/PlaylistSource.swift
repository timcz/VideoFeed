//
//  PlaylistSource.swift
//  VideoFeed
//
//  Created by Timothy Czyrnyj on 2025-10-15.
//


import Foundation

protocol PlaylistSource {
    func playlist() -> [URL]
}

struct ManifestResponse: Decodable {
    let videos: [String]
}

final class NetworkPlaylistSource: PlaylistSource {
    enum Error: Swift.Error {
        case networkError
        case decodingError(Swift.Error)
        case parsingError
    }
    
    private let url: URL = URL(string: "https://cdn.dev.airxp.app/AgentVideos-HLS-Progressive/manifest.json")!
    private var videos: [URL] = []
    
    func playlist() -> [URL] {
        videos
    }
    
    func fetchPlaylist() async throws -> () {
        let request = URLRequest(url: url)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw Error.networkError
        }
        
        do {
            let manifest = try JSONDecoder().decode(ManifestResponse.self, from: data)
            videos = manifest.videos.compactMap(URL.init(string:))
        } catch {
            throw Error.decodingError(error)
        }
        
        if videos.count == 0 {
            throw Error.parsingError
        }
    }
}
