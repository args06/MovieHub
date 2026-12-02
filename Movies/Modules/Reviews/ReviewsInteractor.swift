//
//  ReviewsInteractor.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

protocol ReviewsInteracting: Sendable {
    func fetchReviews(movieID: Int, page: Int) async throws -> Page<Review>
}

struct ReviewsInteractor: ReviewsInteracting {
    let repository: MovieRepository

    func fetchReviews(movieID: Int, page: Int) async throws -> Page<Review> {
        try await repository.reviews(movieID: movieID, page: page)
    }
}
