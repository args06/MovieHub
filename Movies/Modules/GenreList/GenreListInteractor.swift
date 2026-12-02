//
//  GenreListInteractor.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

protocol GenreListInteracting: Sendable {
    func fetchGenres() async throws -> [Genre]
}

struct GenreListInteractor: GenreListInteracting {
    let repository: MovieRepository

    func fetchGenres() async throws -> [Genre] {
        try await repository.genres().sorted { $0.name < $1.name }
    }
}
