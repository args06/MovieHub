//
//  GenreListView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct GenreListView: View {
    @State private var presenter: GenreListPresenter

    init(presenter: GenreListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        StateView(state: presenter.state, emptyMessage: "No genres found",
                  retry: { Task { await presenter.load() } }, loadingKind: .genres) {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(presenter.genres) { genre in
                        Button { presenter.didSelect(genre) } label: {
                            GenreRowView(genre: genre)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Genres")
        .task { await presenter.load() }
    }
}
