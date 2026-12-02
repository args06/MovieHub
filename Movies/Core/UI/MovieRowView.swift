//
//  MovieRowView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieRowView: View {
    let row: MovieRowData

    var body: some View {
        HStack(spacing: 16) {
            MediaImage(url: row.backdropPath.flatMap { ImageURL.backdrop($0, size: "w300") }
                       ?? ImageURL.poster(row.posterPath, size: "w185"))
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(row.title).font(.headline).lineLimit(2)
                Text(row.releaseDate)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let rating = row.rating {
                    Label {
                        Text(rating + "/10")
                    } icon: {
                        Image(systemName: "star.fill").foregroundStyle(.yellow)
                    }
                    .font(.caption)
                    .accessibilityLabel("Rating " + rating + " out of 10")
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
        .contentShape(Rectangle())
    }
}
