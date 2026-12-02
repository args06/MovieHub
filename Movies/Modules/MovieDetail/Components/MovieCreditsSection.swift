//
//  MovieCreditsSection.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieCreditsSection: View {
    let state: LoadState
    let credits: MovieCredits?
    let previewCast: [MovieCastMember]
    let hasMoreCast: Bool
    let load: @MainActor () async -> Void
    let onSeeMore: @MainActor () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch state {
            case .idle, .loading:
                Text("Cast & crew").font(.headline)
                HorizontalSkeleton(width: 108, height: 140)
            case .failed(let message):
                Text("Cast & crew").font(.headline)
                DetailSectionError(message: message, retry: load)
            case .empty:
                Text("Cast & crew").font(.headline)
                Text("Cast and crew information unavailable.").foregroundStyle(.secondary)
            case .loaded:
                if let credits = credits {
                    if !credits.directors.isEmpty {
                        Text(credits.directors.count == 1 ? "Director" : "Directors").font(.headline)
                        ForEach(credits.directors) { director in
                            HStack(spacing: 12) {
                                MediaImage(url: ImageURL.profile(director.profilePath), placeholderSymbol: "person.fill")
                                    .frame(width: 48, height: 48)
                                    .clipShape(Circle())
                                    .accessibilityHidden(true)
                                Text(director.name).font(.subheadline.weight(.medium))
                            }
                        }
                    }
                    if !credits.cast.isEmpty {
                        Text("Top cast").font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(alignment: .top, spacing: 12) {
                                ForEach(previewCast) { member in
                                    VStack(alignment: .leading, spacing: 5) {
                                        MediaImage(url: ImageURL.profile(member.person.profilePath), placeholderSymbol: "person.fill")
                                            .frame(width: 108, height: 140)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                            .accessibilityHidden(true)
                                        Text(member.person.name).font(.subheadline.weight(.semibold)).lineLimit(2)
                                        if !member.character.isEmpty {
                                            Text(member.character).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                        }
                                    }
                                    .frame(width: 108, alignment: .leading)
                                    .accessibilityElement(children: .combine)
                                }
                            }
                        }
                        if hasMoreCast {
                            Button(action: onSeeMore) {
                                Text("See more").frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
        }
        .task { await load() }
    }
}
