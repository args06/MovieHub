//
//  MovieDetailViewData.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct MovieDetailViewData: Equatable {
    let title: String
    let tagline: String
    let overview: String
    let media: [MovieMedia]
    let genreItems: [Genre]
    let releaseDate: String
    let runtime: String?
    let rating: String?
    let voteCount: String?
}

extension MovieDetailViewData {
static func make(_ info: MovieDetailInfo) -> MovieDetailViewData {
        let d = info.detail
        let runtime: String? = d.runtimeMinutes.flatMap { minutes in
            guard minutes > 0 else { return nil }
            return minutes >= 60 ? "\(minutes / 60)h \(minutes % 60)m" : "\(minutes)m"
        }
        var media: [MovieMedia] = []
        if let key = info.trailerKey { media.append(.trailer(key)) }
        var seen = Set<String>()
        media += info.images.filter { seen.insert($0.path).inserted }.prefix(10).map { .backdrop($0.path) }
        if info.images.isEmpty {
            if let path = d.backdropPath { media.append(.backdrop(path)) }
            else if let path = d.posterPath { media.append(.poster(path)) }
        }
        return MovieDetailViewData(
            title: d.title,
            tagline: d.tagline,
            overview: d.overview.isEmpty ? "No overview available." : d.overview,
            media: media, genreItems: d.genres,
            releaseDate: MovieDateFormatter.display(d.releaseDate, style: .long), runtime: runtime,
            rating: d.voteCount > 0 ? String(format: "%.1f", d.rating) : nil,
            voteCount: d.voteCount > 0 ? d.voteCount.formatted() : nil)
    }
}
