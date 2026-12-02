//
//  TrailerPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Combine
import Foundation
import Observation
import YouTubePlayerKit

@MainActor @Observable
final class TrailerPresenter {
    private let videoKey: String
    @ObservationIgnored @Inject private var makePlayback: TrailerPlaybackFactory
    private(set) var playback: (any TrailerPlayback)?
    private(set) var state: LoadState = .idle
    @ObservationIgnored private var subscriptions = Set<AnyCancellable>()

    init(videoKey: String, makePlayback: TrailerPlaybackFactory? = nil) {
        self.videoKey = videoKey
        _makePlayback = Inject(makePlayback)
    }

    private var isValid: Bool {
        videoKey.range(of: #"^[A-Za-z0-9_-]{6,20}$"#, options: .regularExpression) != nil
    }

    var embedURL: URL? {
        guard isValid else { return nil }
        return URL(string: "https://www.youtube.com/embed/\(videoKey)?playsinline=1&rel=0")
    }

    var watchURL: URL? {
        guard isValid else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(videoKey)")
    }

    var thumbnailURL: URL? {
        guard isValid else { return nil }
        return URL(string: "https://i.ytimg.com/vi/\(videoKey)/hqdefault.jpg")
    }

    func start() {
        guard isValid, playback == nil else { return }
        let playback = makePlayback(videoKey)
        self.playback = playback
        state = .loading

        let player = playback.player
        playback.statePublisher
            .sink { [weak self, weak player] state in
                guard let self, let player, self.playback?.player === player else { return }
                switch state {
                case .idle:
                    self.state = .loading
                case .ready:
                    self.state = .loaded
                case .error(let error):
                    self.state = .failed(Self.message(for: error))
                }
            }
            .store(in: &subscriptions)

        // Playback can begin even if the iframe's ready callback was missed.
        // In that case let YouTube's own controls display buffering progress.
        playback.playbackStatePublisher
            .sink { [weak self, weak player] playbackState in
                guard let self, let player, self.playback?.player === player,
                      self.state == .loading, playbackState != .unstarted else { return }
                self.state = .loaded
            }
            .store(in: &subscriptions)
    }

    func retry() {
        guard case .failed = state else { return }
        reset()
        start()
    }

    func reset() {
        subscriptions.removeAll()
        state = .idle
        guard let previous = playback else { return }
        playback = nil
        Task { await previous.pause() }
    }

    static func message(for error: YouTubePlayer.Error) -> String {
        switch error {
        case .didFailNavigation(let underlying), .didFailProvisionalNavigation(let underlying), .setupFailed(let underlying):
            let nsError = underlying as NSError
            if nsError.domain == NSURLErrorDomain, nsError.code == URLError.timedOut.rawValue {
                return NetworkError.timeout.userMessage
            }
            if nsError.domain == NSURLErrorDomain, nsError.code == URLError.notConnectedToInternet.rawValue {
                return NetworkError.offline.userMessage
            }
            return "Couldn't load the trailer."
        case .notFound:
            return "This trailer is no longer available."
        case .embeddedVideoPlayingNotAllowed:
            return "This trailer can only be watched on YouTube."
        default:
            return "Couldn't load the trailer."
        }
    }
}
