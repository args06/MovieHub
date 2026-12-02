//
//  FavoriteMovieRecord.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import SwiftData

@Model
final class FavoriteMovieRecord {
    @Attribute(.unique) var movieID: Int
    var title: String
    var posterPath: String?
    var backdropPath: String?
    var releaseDate: String
    var voteCount: Int?
    var rating: Double
    var savedAt: Date

    init(movie: Movie) {
        movieID = movie.id
        title = movie.title
        posterPath = movie.posterPath
        backdropPath = movie.backdropPath
        releaseDate = movie.releaseDate
        voteCount = movie.voteCount
        rating = movie.rating
        savedAt = Date()
    }

    var movie: Movie {
        Movie(id: movieID, title: title, posterPath: posterPath,
              releaseDate: releaseDate, rating: rating, backdropPath: backdropPath, voteCount: voteCount)
    }
}
