//
//  PaginationFooterView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct PaginationFooterView: View {
    let footer: PaginationFooter
    let onRetry: @MainActor () async -> Void
    var loadingKind: SkeletonKind = .movies

    var body: some View {
        switch footer {
        case .none: EmptyView()
        case .loading:
            SkeletonRow(kind: loadingKind)
                .shimmer()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading more")
        case .retry, .more:
            Button(footer == .more ? "Load more" : "Couldn't load more. Tap to retry") {
                Task { await onRetry() }
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
    }
}
