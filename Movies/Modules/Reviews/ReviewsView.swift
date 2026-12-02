//
//  ReviewsView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct ReviewsView: View {
    @State private var presenter: ReviewsPresenter

    init(presenter: ReviewsPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        StateView(state: presenter.state,
                  emptyMessage: "No reviews yet",
                  retry: { Task { await presenter.load() } }, loadingKind: .reviews) {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(presenter.rows) { row in
                        ReviewRowView(row: row)
                            .task { await presenter.willDisplay(row.id) }
                    }
                    PaginationFooterView(footer: presenter.footer, onRetry: presenter.retryNextPage, loadingKind: .reviews)
                }
                .padding()
            }
        }
        .navigationTitle("Reviews")
        .navigationBarTitleDisplayMode(.inline)
        .task { await presenter.load() }
    }
}
