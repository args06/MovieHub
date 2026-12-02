//
//  MovieRowData.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct MovieRowData: Identifiable, Equatable, Sendable {
    let id: Int
    let title: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String
    let rating: String?

    init(movie: Movie) {
        id = movie.id
        title = movie.title
        posterPath = movie.posterPath
        backdropPath = movie.backdropPath
        releaseDate = MovieDateFormatter.display(movie.releaseDate)
        let hasRating = movie.voteCount.map { $0 > 0 } ?? (movie.rating > 0)
        rating = hasRating ? String(format: "%.1f", movie.rating) : nil
    }
}

