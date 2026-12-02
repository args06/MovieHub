//
//  CastListView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct CastListView: View {
    @State private var presenter: CastListPresenter

    init(presenter: CastListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        StateView(state: presenter.state, emptyMessage: "No cast available",
                  retry: { Task { await presenter.load() } }, loadingKind: .cast) {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(presenter.members) { member in
                        CastMemberRow(member: member)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Cast")
        .navigationBarTitleDisplayMode(.inline)
        .task { await presenter.load() }
    }
}
