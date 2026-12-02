//
//  MovieDetailInteractor.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

struct MovieDetailInfo: Sendable {
    let detail: MovieDetail
    let trailerKey: String?
    var images: [MovieImage] = []
}

protocol MovieCreditsInteracting: Sendable {
    func fetchCredits(movieID: Int) async throws -> MovieCredits
}

protocol MovieDetailInteracting: MovieCreditsInteracting {
    func fetchInfo(movieID: Int) async throws -> MovieDetailInfo
    func fetchPreviewReviews(movieID: Int) async throws -> [Review]
    func fetchWatchAvailability(movieID: Int) async throws -> MovieWatchAvailability
    func fetchRecommendations(movieID: Int) async throws -> [Movie]
}

struct MovieDetailInteractor: MovieDetailInteracting {
    let repository: MovieRepository

    func fetchInfo(movieID: Int) async throws -> MovieDetailInfo {
        async let detail = repository.detail(id: movieID)
        async let videos = try? repository.videos(movieID: movieID)
        async let images = try? repository.images(movieID: movieID)
        let info = try await detail
        return MovieDetailInfo(detail: info, trailerKey: Self.bestTrailerKey(in: await videos ?? []), images: await images ?? [])
    }

    func fetchPreviewReviews(movieID: Int) async throws -> [Review] {
        let page = try await repository.reviews(movieID: movieID, page: 1)
        var seen = Set<String>()
        return Array(page.items.filter { seen.insert($0.id).inserted }.prefix(5))
    }

    func fetchCredits(movieID: Int) async throws -> MovieCredits {
        let credits = try await repository.credits(movieID: movieID)
        var directorIDs = Set<Int>()
        var castIDs = Set<Int>()
        let directors = credits.directors.filter { directorIDs.insert($0.id).inserted }
        let cast = credits.cast.sorted { $0.order < $1.order }
            .filter { castIDs.insert($0.id).inserted }
        return MovieCredits(directors: directors, cast: cast)
    }

    func fetchWatchAvailability(movieID: Int) async throws -> MovieWatchAvailability {
        let availability = try await repository.watchProviders(movieID: movieID, region: AppConfig.watchRegion)
        let groups = availability.groups.map { group in
            var seen = Set<Int>()
            let providers = group.providers.sorted { $0.priority < $1.priority }
                .filter { seen.insert($0.id).inserted }
            return WatchProviderGroup(kind: group.kind, providers: providers)
        }
        return MovieWatchAvailability(region: availability.region, link: availability.link, groups: groups)
    }

    func fetchRecommendations(movieID: Int) async throws -> [Movie] {
        let page = try await repository.recommendations(movieID: movieID, page: 1)
        var seen = Set<Int>()
        return Array(page.items.filter { $0.id != movieID && seen.insert($0.id).inserted }.prefix(12))
    }

    static func bestTrailerKey(in videos: [Video]) -> String? {
        let youtube = videos.filter {
            $0.site.lowercased() == "youtube" &&
            $0.key.range(of: #"^[A-Za-z0-9_-]{6,20}$"#, options: .regularExpression) != nil
        }
        let trailers = youtube.filter { $0.type == "Trailer" }
        let pick = trailers.first(where: \.official)
            ?? trailers.first
            ?? youtube.first(where: { $0.type == "Teaser" })
        return pick?.key
    }
}
