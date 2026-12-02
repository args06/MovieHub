//
//  DashboardInteractor.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

protocol DashboardInteracting: Sendable {
    func fetchMovies(query: String, page: Int) async throws -> Page<Movie>
}

struct DashboardInteractor: DashboardInteracting {
    let repository: MovieRepository

    func fetchMovies(query: String, page: Int) async throws -> Page<Movie> {
        if query.isEmpty {
            return try await repository.popularMovies(page: page)
        }
        return try await repository.searchMovies(query: query, page: page)
    }
}
