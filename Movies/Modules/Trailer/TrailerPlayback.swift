//
//  TrailerPlayback.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Combine
import Foundation
import YouTubePlayerKit

@MainActor
protocol TrailerPlayback: AnyObject {
    var player: YouTubePlayer { get }
    var statePublisher: AnyPublisher<YouTubePlayer.State, Never> { get }
    var playbackStatePublisher: AnyPublisher<YouTubePlayer.PlaybackState, Never> { get }
    func pause() async
}

extension TrailerPlayback {
    var statePublisher: AnyPublisher<YouTubePlayer.State, Never> {
        player.statePublisher.eraseToAnyPublisher()
    }

    var playbackStatePublisher: AnyPublisher<YouTubePlayer.PlaybackState, Never> {
        player.playbackStatePublisher.eraseToAnyPublisher()
    }
}

@MainActor
final class YouTubeTrailerPlayback: TrailerPlayback {
    let player: YouTubePlayer

    init(videoKey: String) {
        player = YouTubePlayer(
            source: .video(id: videoKey),
            parameters: .init(autoPlay: true, showControls: true),
            configuration: .init(fullscreenMode: .system, allowsInlineMediaPlayback: true,
                                 htmlBuilder: Self.htmlBuilder())
        )
    }

    static func htmlBuilder() -> YouTubePlayer.HTMLBuilder {
        let defaultProvider = YouTubePlayer.HTMLBuilder.defaultHTMLProvider()
        return .init { builder, options in
            let html = try defaultProvider(builder, options)
            let variable = NSRegularExpression.escapedPattern(for: builder.youTubePlayerJavaScriptVariableName)

            let initialResize = variable + #"\.setSize\(\s*window\.innerWidth,\s*window\.innerHeight\s*\);"#
            return html.replacingOccurrences(of: initialResize, with: "", options: .regularExpression)
        }
    }

    func pause() async {
        if case .ready = player.state {
            try? await player.pause()
        }
    }
}
