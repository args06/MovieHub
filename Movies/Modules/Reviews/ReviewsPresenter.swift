//
//  ReviewsPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import Observation

struct ReviewRowData: Identifiable, Equatable, Sendable {
    let id: String
    let author: String
    let rating: String?
    let date: String?
    let content: String

    init(review: Review) {
        id = review.id
        author = review.author
        rating = review.rating.map { "★ \($0.formatted())/10" }
        date = review.createdAt?.formatted(date: .abbreviated, time: .omitted)
        content = review.content
    }
}

@MainActor @Observable
final class ReviewsPresenter {
    private let paginator: Paginator<ReviewRowData>

    init(movieID: Int, interactor: (any ReviewsInteracting)? = nil) {
        let interactor = Inject<any ReviewsInteracting>(interactor).wrappedValue
        self.paginator = Paginator { page in
            try await interactor.fetchReviews(movieID: movieID, page: page).map(ReviewRowData.init(review:))
        }
    }

    var state: LoadState { paginator.state }
    var footer: PaginationFooter { paginator.footer }
    var rows: [ReviewRowData] { paginator.items }

    func load() async { await paginator.loadFirstPage() }
    func willDisplay(_ reviewID: String) async { await paginator.loadNextIfNeeded(currentID: reviewID) }
    func retryNextPage() async { await paginator.retryNextPage() }

}
