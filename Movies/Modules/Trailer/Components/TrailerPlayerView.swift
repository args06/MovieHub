//
//  TrailerPlayerView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI
import YouTubePlayerKit

struct TrailerPlayerView: View {
    let presenter: TrailerPresenter
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if let playback = presenter.playback {
                ZStack {
                    YouTubePlayerView(playback.player)
                        .id(ObjectIdentifier(playback))

                    switch presenter.state {
                    case .idle, .loading:
                        ProgressView()
                            .tint(.white)
                            .accessibilityLabel("Loading trailer")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .allowsHitTesting(false)
                    case .failed(let message):
                        playbackError(message)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.black)
                    case .loaded, .empty:
                        EmptyView()
                    }
                }
            } else if presenter.watchURL != nil {
                Button {
                    presenter.start()
                } label: {
                    ZStack {
                        MediaImage(url: presenter.thumbnailURL)
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 54))
                            .foregroundStyle(.white)
                            .shadow(radius: 4)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Play trailer")
            } else {
                ContentUnavailableView("Trailer unavailable", systemImage: "film")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .onDisappear { presenter.reset() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { presenter.reset() }
        }
    }

    private var retryButton: some View {
        Button("Retry", action: presenter.retry)
    }

    @ViewBuilder private var watchLink: some View {
        if let url = presenter.watchURL {
            Link("Watch on YouTube", destination: url)
        }
    }

    private func playbackError(_ message: String) -> some View {
        VStack(spacing: 8) {
            Text(message).foregroundStyle(.white)
            retryButton
            watchLink
        }
        .padding()
    }
}
