//
//  MovieReviewsSection.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieReviewsSection: View {
    let state: LoadState
    let reviews: [ReviewRowData]
    let load: @MainActor () async -> Void
    let onSeeMore: @MainActor () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("User reviews").font(.headline)

            switch state {
            case .idle, .loading:
                VStack(spacing: 12) {
                    ForEach(0..<2, id: \.self) { _ in SkeletonRow(kind: .reviews) }
                }
                .shimmer()
                .accessibilityHidden(true)
            case .empty:
                Text("No reviews yet").foregroundStyle(.secondary)
            case .failed(let message):
                Text(message).font(.subheadline).foregroundStyle(.secondary)
                Button("Retry") {
                    Task { await load() }
                }
                .buttonStyle(.bordered)
            case .loaded:
                ForEach(reviews) { review in
                    ReviewRowView(row: review)
                }

                Button(action: onSeeMore) {
                    Text("See more").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .task { await load() }
    }
}
