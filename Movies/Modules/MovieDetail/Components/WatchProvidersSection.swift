//
//  WatchProvidersSection.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct WatchProvidersSection: View {
    let state: LoadState
    let availability: MovieWatchAvailability?
    let load: @MainActor () async -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Where to watch").font(.headline)
            Text("Indonesia").font(.subheadline).foregroundStyle(.secondary)

            switch state {
            case .idle, .loading:
                HorizontalSkeleton(width: 54, height: 54, count: 5)
            case .empty:
                Text("No streaming availability listed for Indonesia.").foregroundStyle(.secondary)
            case .failed(let message):
                DetailSectionError(message: message, retry: load)
            case .loaded:
                if let availability = availability {
                    ForEach(availability.groups) { group in
                        Text(group.kind.rawValue).font(.subheadline.weight(.semibold))
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(alignment: .top, spacing: 12) {
                                ForEach(group.providers) { provider in
                                    VStack(spacing: 6) {
                                        MediaImage(url: ImageURL.logo(provider.logoPath), placeholderSymbol: "tv")
                                            .frame(width: 54, height: 54)
                                            .clipShape(RoundedRectangle(cornerRadius: 9))
                                            .accessibilityHidden(true)
                                        Text(provider.name)
                                            .font(.caption)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(2)
                                    }
                                    .frame(width: 76)
                                    .accessibilityElement(children: .combine)
                                }
                            }
                        }
                    }
                    if let link = availability.link, link.scheme == "https" || link.scheme == "http" {
                        Link(destination: link) {
                            Label("View watch options", systemImage: "arrow.up.right.square")
                                .font(.subheadline)
                        }
                    }
                    Link("Availability data by JustWatch", destination: URL(string: "https://www.justwatch.com")!)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .task { await load() }
    }
}
