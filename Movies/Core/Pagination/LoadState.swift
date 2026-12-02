//
//  LoadState.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation

enum LoadState: Equatable {
    case idle, loading, loaded, empty
    case failed(String)
}

extension Error {
    var userMessage: String {
        (self as? LocalizedError)?.errorDescription ?? localizedDescription
    }
}


@MainActor
final class ViewLoadTask {
    private var task: Task<Void, Never>?

    func run(_ operation: @escaping @MainActor () async -> Void) async {
        if let task {
            await task.value
            return
        }
        guard !Task.isCancelled else { return }
        let newTask = Task {
            await operation()
            self.task = nil
        }
        task = newTask
        await newTask.value
    }

    func cancel() { task?.cancel() }
}
