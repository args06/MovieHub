//
//  DependencyContainer.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftData

typealias TrailerPlaybackFactory = @MainActor (String) -> any TrailerPlayback

@propertyWrapper
struct Inject<Value> {
    private let override: Value?

    init() {
        override = nil
    }

    init(_ override: Value?) {
        self.override = override
    }

    @MainActor var wrappedValue: Value {
        override ?? DependencyContainer.shared.resolve()
    }
}

@MainActor
final class DependencyContainer {
    static let shared = DependencyContainer()

    private var dependencies: [ObjectIdentifier: Any] = [:]

    private init() {
        let client = APIClient()
        let movies = TMDBMovieRepository(client: client)
        let modelContainer = Result { try ModelContainer(for: FavoriteMovieRecord.self) }
        let favorites = SwiftDataFavoriteMovieRepository(container: modelContainer)

        register((any HTTPClient).self, value: client)
        register((any MovieRepository).self, value: movies)
        register((any FavoriteMovieRepository).self, value: favorites)
        register(ImageLoader.self, value: ImageLoader())

        register((any DashboardInteracting).self, value: DashboardInteractor(repository: movies))
        register((any GenreListInteracting).self, value: GenreListInteractor(repository: movies))
        register((any MovieListInteracting).self, value: MovieListInteractor(repository: movies))
        let detail = MovieDetailInteractor(repository: movies)
        register((any MovieDetailInteracting).self, value: detail)
        register((any MovieCreditsInteracting).self, value: detail)
        register((any ReviewsInteracting).self, value: ReviewsInteractor(repository: movies))
        register((any FavoritesInteracting).self, value: FavoritesInteractor(repository: favorites))

        let makePlayback: TrailerPlaybackFactory = { YouTubeTrailerPlayback(videoKey: $0) }
        register(TrailerPlaybackFactory.self, value: makePlayback)
    }

    private func register<Value>(_ type: Value.Type, value: Value) {
        dependencies[ObjectIdentifier(type)] = value
    }

    func resolve<Value>() -> Value {
        guard let value = dependencies[ObjectIdentifier(Value.self)] as? Value else {
            preconditionFailure("Dependency not registered: \(Value.self)")
        }
        return value
    }
}
