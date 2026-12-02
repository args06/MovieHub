//
//  MovieListInteractor.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

protocol MovieListInteracting: Sendable {
    func fetchMovies(genreID: Int, page: Int) async throws -> Page<Movie>
}

struct MovieListInteractor: MovieListInteracting {
    let repository: MovieRepository

    func fetchMovies(genreID: Int, page: Int) async throws -> Page<Movie> {
        try await repository.movies(genreID: genreID, page: page)
    }
}
