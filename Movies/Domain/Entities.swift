//
//  Entities.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct Genre: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
}

struct Movie: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let posterPath: String?
    let releaseDate: String
    let rating: Double
    var backdropPath: String? = nil
    var voteCount: Int? = nil
}

struct MovieDetail: Hashable, Sendable {
    let id: Int
    let title: String
    let tagline: String
    let overview: String
    let posterPath: String?
    let releaseDate: String
    let runtimeMinutes: Int?
    let rating: Double
    let voteCount: Int
    let genres: [Genre]
    var backdropPath: String? = nil
}
