//
//  DetailSectionError.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import SwiftUI

struct DetailSectionError: View {
    let message: String
    let retry: @MainActor () async -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message).font(.subheadline).foregroundStyle(.secondary)
            Button("Retry") { Task { await retry() } }
                .buttonStyle(.bordered)
        }
    }
}
