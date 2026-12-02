//
//  MovieRecommendationsSection.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieRecommendationsSection: View {
    let state: LoadState
    let movies: [MovieRowData]?
    let load: @MainActor () async -> Void
    let onSelect: @MainActor (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommended movies").font(.headline)

            switch state {
            case .idle, .loading:
                HorizontalSkeleton(width: 120, height: 180)
            case .empty:
                Text("No recommendations yet.").foregroundStyle(.secondary)
            case .failed(let message):
                DetailSectionError(message: message, retry: load)
            case .loaded:
                if let movies = movies {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(alignment: .top, spacing: 12) {
                            ForEach(movies) { movie in
                                Button {
                                    onSelect(movie.id)
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        MediaImage(url: ImageURL.poster(movie.posterPath, size: "w185")
                                                   ?? movie.backdropPath.flatMap { ImageURL.backdrop($0, size: "w300") })
                                            .frame(width: 120, height: 180)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                            .accessibilityHidden(true)
                                        Text(movie.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                                        if let rating = movie.rating {
                                            Label {
                                                Text(rating + "/10")
                                            } icon: {
                                                Image(systemName: "star.fill").foregroundStyle(.yellow)
                                            }
                                            .font(.caption)
                                        }
                                    }
                                    .frame(width: 120, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .task { await load() }
    }
}
