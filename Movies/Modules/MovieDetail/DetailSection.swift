//
//  DetailSection.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Observation

@MainActor @Observable
final class DetailSection<Value> {
    private(set) var state: LoadState = .idle
    private(set) var value: Value?

    @ObservationIgnored private let loadTask = ViewLoadTask()

    func load(fetch: @escaping @MainActor () async throws -> Value,
              isEmpty: @escaping @MainActor (Value) -> Bool) async {
        guard state != .loaded, state != .empty else { return }
        await loadTask.run {
            self.state = .loading
            do {
                let result = try await fetch()
                try Task.checkCancellation()
                self.value = result
                self.state = isEmpty(result) ? .empty : .loaded
            } catch {
                self.state = Task.isCancelled ? .idle : .failed(error.userMessage)
            }
        }
    }
}
