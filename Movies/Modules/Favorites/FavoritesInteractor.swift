//
//  FavoritesInteractor.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

@MainActor
protocol FavoritesInteracting {
    func fetchFavorites() throws -> [Movie]
    func isFavorite(id: Int) throws -> Bool
    func setFavorite(_ favorite: Bool, movie: Movie) throws
    func removeFavorite(id: Int) throws
}

@MainActor
struct FavoritesInteractor: FavoritesInteracting {
    let repository: any FavoriteMovieRepository

    func fetchFavorites() throws -> [Movie] { try repository.movies() }
    func isFavorite(id: Int) throws -> Bool { try repository.contains(id: id) }
    func setFavorite(_ favorite: Bool, movie: Movie) throws {
        if favorite { try repository.save(movie) }
        else { try repository.remove(id: movie.id) }
    }
    func removeFavorite(id: Int) throws { try repository.remove(id: id) }
}
