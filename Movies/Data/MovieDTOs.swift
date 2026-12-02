//
//  MovieDTOs.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct GenresDTO: Decodable, Sendable { let genres: [GenreDTO] }
struct GenreDTO: Decodable, Sendable { let id: Int; let name: String }

struct MovieDTO: Decodable, Sendable {
    let adult: Bool?
    let id: Int
    let title: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?
}

struct MovieDetailDTO: Decodable, Sendable {
    let id: Int
    let title: String
    let tagline: String?
    let backdropPath: String?
    let overview: String?
    let posterPath: String?
    let releaseDate: String?
    let runtime: Int?
    let voteAverage: Double?
    let voteCount: Int?
    let genres: [GenreDTO]?
}
