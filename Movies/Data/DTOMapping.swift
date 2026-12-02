//
//  DTOMapping.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

extension Genre { init(dto: GenreDTO) { self.init(id: dto.id, name: dto.name) } }

extension Movie {
    init(dto: MovieDTO) {
        self.init(id: dto.id, title: dto.title, posterPath: dto.posterPath,
                  releaseDate: dto.releaseDate ?? "", rating: dto.voteAverage ?? 0, backdropPath: dto.backdropPath, voteCount: dto.voteCount)
    }
}

extension MovieDetail {
    init(dto: MovieDetailDTO) {
        self.init(id: dto.id, title: dto.title, tagline: dto.tagline ?? "",
                  overview: dto.overview ?? "", posterPath: dto.posterPath,
                  releaseDate: dto.releaseDate ?? "", runtimeMinutes: dto.runtime,
                  rating: dto.voteAverage ?? 0, voteCount: dto.voteCount ?? 0,
                  genres: (dto.genres ?? []).map(Genre.init(dto:)), backdropPath: dto.backdropPath)
    }
}

extension Review {
    init(dto: ReviewDTO) {
        self.init(id: dto.id, author: dto.author, content: dto.content,
                  rating: dto.authorDetails?.rating, createdAt: DateParsing.iso(dto.createdAt))
    }
}

extension Video {
    init(dto: VideoDTO) {
        self.init(id: dto.id, key: dto.key, site: dto.site, type: dto.type, official: dto.official ?? false)
    }
}


extension MovieCastMember {
    init(dto: CastCreditDTO) {
        self.init(person: MoviePerson(id: dto.id, name: dto.name, profilePath: dto.profilePath),
                  character: dto.character ?? "", order: dto.order ?? Int.max)
    }
}

extension WatchProvider {
    init(dto: WatchProviderDTO) {
        self.init(id: dto.providerId, name: dto.providerName, logoPath: dto.logoPath,
                  priority: dto.displayPriority ?? Int.max)
    }
}
