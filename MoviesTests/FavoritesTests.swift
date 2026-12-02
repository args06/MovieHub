//
//  FavoritesTests.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftData
import Testing
@testable import Movies

@MainActor
struct FavoritesTests {
    @Test func repositoryStoresUniqueMoviesAndRemovesThem() throws {
        let container = try ModelContainer(for: FavoriteMovieRecord.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let repository = SwiftDataFavoriteMovieRepository(container: .success(container))
        let movie = makeMovies(1...1)[0]
        try repository.save(movie)
        try repository.save(movie)
        #expect(try repository.movies() == [movie])
        #expect(try repository.contains(id: movie.id))
        try repository.remove(id: movie.id)
        try repository.remove(id: movie.id)
        #expect(try repository.movies().isEmpty)
    }

    @Test func interactorsShareTheStore() throws {
        let repository = MemoryFavoriteRepository()
        let first = FavoritesInteractor(repository: repository)
        let second = FavoritesInteractor(repository: repository)
        let movie = makeMovies(1...1)[0]
        try first.setFavorite(true, movie: movie)
        #expect(try second.isFavorite(id: movie.id))
        #expect(try second.fetchFavorites() == [movie])
        try second.removeFavorite(id: movie.id)
        #expect(try !first.isFavorite(id: movie.id))
    }

    @Test func storageFailurePropagatesAndKeepsSavedMovies() throws {
        let repository = MemoryFavoriteRepository()
        let movie = makeMovies(1...1)[0]
        try repository.save(movie)
        let sut = FavoritesInteractor(repository: repository)
        repository.error = NetworkError.unknown
        #expect(throws: NetworkError.unknown) {
            try sut.removeFavorite(id: movie.id)
        }
        repository.error = nil
        #expect(try sut.fetchFavorites() == [movie])
    }
}
