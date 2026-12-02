//
//  StateView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct StateView<Content: View>: View {
    let state: LoadState
    let emptyMessage: String
    let retry: () -> Void
    var loadingKind: SkeletonKind = .movies
    @ViewBuilder let content: () -> Content

    var body: some View {
        switch state {
        case .idle, .loading:
            LoadingSkeleton(kind: loadingKind)
        case .empty:
            GeometryReader { geometry in
                ScrollView {
                    ContentUnavailableView(emptyMessage, systemImage: "film")
                        .frame(minHeight: geometry.size.height)
                }
                .defaultScrollAnchor(.top)
            }
        case .failed(let message):
            ContentUnavailableView {
                Label("Something went wrong", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Try again", action: retry)
            }
        case .loaded:
            content()
        }
    }
}
