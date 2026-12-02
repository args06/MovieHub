//
//  MovieInformationView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieInformationView: View {
    let data: MovieDetailViewData
    let onSelectGenre: @MainActor (Genre) -> Void

    var body: some View {
        Group {
            HStack(alignment: .top) {
                Text(data.title).font(.title.bold())
                Spacer(minLength: 12)
                if let rating = data.rating {
                    VStack(alignment: .trailing, spacing: 4) {
                        Label {
                            Text(rating + "/10")
                        } icon: {
                            Image(systemName: "star.fill").foregroundStyle(.yellow)
                        }
                        .font(.subheadline)
                        .accessibilityLabel("Rating " + rating + " out of 10")
                        if let count = data.voteCount {
                            Text(count + " votes").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !data.tagline.isEmpty {
                Text(data.tagline).italic().foregroundStyle(.secondary)
            }

            Label("Released: " + data.releaseDate, systemImage: "calendar")
                .foregroundStyle(.secondary)
            if let runtime = data.runtime {
                Label(runtime, systemImage: "clock")
                    .foregroundStyle(.secondary)
            }

            if !data.genreItems.isEmpty {
                Text("Genres").font(.headline)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(data.genreItems) { genre in
                            Button { onSelectGenre(genre) } label: {
                                Text(genre.name)
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.accentColor.opacity(0.12), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            Text("About").font(.headline)
            Text(data.overview)
        }
    }
}
