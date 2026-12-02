//
//  MovieDetailContentView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct MovieDetailContentView: View {
    let data: MovieDetailViewData
    let presenter: MovieDetailPresenter

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                MediaCarousel(items: data.media, trailer: presenter.inlineTrailer)

                MovieInformationView(data: data, onSelectGenre: presenter.didSelectGenre)

                MovieCreditsSection(
                    state: presenter.credits.state,
                    credits: presenter.credits.value,
                    previewCast: presenter.previewCast,
                    hasMoreCast: presenter.hasMoreCast,
                    load: presenter.loadCredits,
                    onSeeMore: presenter.didTapAllCast
                )
                WatchProvidersSection(
                    state: presenter.watchAvailability.state,
                    availability: presenter.watchAvailability.value,
                    load: presenter.loadWatchAvailability
                )
                MovieReviewsSection(
                    state: presenter.reviewsState,
                    reviews: presenter.previewReviews,
                    load: presenter.loadPreviewReviews,
                    onSeeMore: presenter.didTapReviews
                )
                MovieRecommendationsSection(
                    state: presenter.recommendations.state,
                    movies: presenter.recommendations.value,
                    load: presenter.loadRecommendations,
                    onSelect: presenter.didSelectRecommendation
                )
            }
            .padding()
        }
    }
}
