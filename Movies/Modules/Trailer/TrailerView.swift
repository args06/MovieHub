//
//  TrailerView.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct TrailerView: View {
    @State private var presenter: TrailerPresenter

    init(presenter: TrailerPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        TrailerPlayerView(presenter: presenter)
            .aspectRatio(16 / 9, contentMode: .fit)
            .frame(maxHeight: .infinity)
            .navigationTitle("Trailer")
            .navigationBarTitleDisplayMode(.inline)
    }
}
