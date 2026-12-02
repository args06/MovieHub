//
//  MovieRepository.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

protocol MovieRepository: Sendable {
    func genres() async throws -> [Genre]
    func popularMovies(page: Int) async throws -> Page<Movie>
    func searchMovies(query: String, page: Int) async throws -> Page<Movie>
    func movies(genreID: Int, page: Int) async throws -> Page<Movie>
    func detail(id: Int) async throws -> MovieDetail
    func reviews(movieID: Int, page: Int) async throws -> Page<Review>
    func videos(movieID: Int) async throws -> [Video]
    func images(movieID: Int) async throws -> [MovieImage]
    func credits(movieID: Int) async throws -> MovieCredits
    func watchProviders(movieID: Int, region: String) async throws -> MovieWatchAvailability
    func recommendations(movieID: Int, page: Int) async throws -> Page<Movie>
}

struct TMDBMovieRepository: MovieRepository {
    private static let maxPage = 500

    let client: HTTPClient

    func genres() async throws -> [Genre] {
        let dto: GenresDTO = try await client.send(.genres)
        return dto.genres.map(Genre.init(dto:))
    }

    func popularMovies(page: Int) async throws -> Page<Movie> {
        try await moviePage(.discover(page: page))
    }

    func searchMovies(query: String, page: Int) async throws -> Page<Movie> {
        try await moviePage(.search(query: query, page: page))
    }

    func movies(genreID: Int, page: Int) async throws -> Page<Movie> {
        try await moviePage(.discover(genreID: genreID, page: page))
    }

    private func moviePage(_ endpoint: Endpoint) async throws -> Page<Movie> {
        let dto: PagedDTO<MovieDTO> = try await client.send(endpoint)
        return Page(items: dto.results.map(Movie.init(dto:)),
                    page: dto.page,
                    totalPages: min(dto.totalPages, Self.maxPage))
    }

    func detail(id: Int) async throws -> MovieDetail {
        let dto: MovieDetailDTO = try await client.send(.detail(id: id))
        return MovieDetail(dto: dto)
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        let dto: PagedDTO<ReviewDTO> = try await client.send(.reviews(movieID: movieID, page: page))
        return Page(items: dto.results.map(Review.init(dto:)),
                    page: dto.page,
                    totalPages: min(dto.totalPages, Self.maxPage))
    }

    func credits(movieID: Int) async throws -> MovieCredits {
        let dto: MovieCreditsDTO = try await client.send(.credits(movieID: movieID))
        let directors = dto.crew.filter { $0.job == "Director" }.map {
            MoviePerson(id: $0.id, name: $0.name, profilePath: $0.profilePath)
        }
        return MovieCredits(directors: directors, cast: dto.cast.map(MovieCastMember.init(dto:)))
    }

    func watchProviders(movieID: Int, region: String) async throws -> MovieWatchAvailability {
        let dto: WatchProvidersDTO = try await client.send(.watchProviders(movieID: movieID))
        guard let regional = dto.results[region] else {
            return MovieWatchAvailability(region: region, link: nil, groups: [])
        }
        let groups: [(WatchProviderKind, [WatchProviderDTO]?)] = [
            (.streaming, regional.flatrate), (.free, regional.free), (.ads, regional.ads),
            (.rent, regional.rent), (.buy, regional.buy)
        ]
        return MovieWatchAvailability(region: region, link: regional.link, groups: groups.compactMap { kind, items in
            guard let items, !items.isEmpty else { return nil }
            return WatchProviderGroup(kind: kind, providers: items.map(WatchProvider.init(dto:)))
        })
    }

    func recommendations(movieID: Int, page: Int) async throws -> Page<Movie> {
        let dto: PagedDTO<MovieDTO> = try await client.send(.recommendations(movieID: movieID, page: page))
        return Page(items: dto.results.filter { $0.adult != true }.map(Movie.init(dto:)),
                    page: dto.page, totalPages: min(dto.totalPages, Self.maxPage))
    }

    func images(movieID: Int) async throws -> [MovieImage] {
        let dto: MovieImagesDTO = try await client.send(.images(movieID: movieID))
        return dto.backdrops.map { MovieImage(path: $0.filePath) }
    }

    func videos(movieID: Int) async throws -> [Video] {
        let dto: VideosDTO = try await client.send(.videos(movieID: movieID))
        return dto.results.map(Video.init(dto:))
    }
}
