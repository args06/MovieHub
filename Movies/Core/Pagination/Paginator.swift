//
//  Paginator.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Observation

enum PaginationFooter: Equatable { case none, loading, retry, more }

@MainActor @Observable
final class Paginator<Item: Identifiable & Sendable> {
    typealias Fetch = @Sendable (_ page: Int) async throws -> Page<Item>

    private(set) var items: [Item] = []
    private(set) var state: LoadState = .idle
    private(set) var footer: PaginationFooter = .none

    @ObservationIgnored private let fetch: Fetch
    @ObservationIgnored private let prefetchDistance: Int
    @ObservationIgnored private var nextPage = 1
    @ObservationIgnored private var hasMore = false
    @ObservationIgnored private let firstPageTask = ViewLoadTask()
    @ObservationIgnored private let nextPageTask = ViewLoadTask()
    @ObservationIgnored private var knownIDs = Set<Item.ID>()

    init(prefetchDistance: Int = 5, fetch: @escaping Fetch) {
        self.prefetchDistance = prefetchDistance
        self.fetch = fetch
    }

    func loadFirstPage() async {
        guard state != .loaded, state != .empty else { return }
        await firstPageTask.run {
            self.state = .loading
            do {
                let page = try await self.fetch(1)
                try Task.checkCancellation()
                self.append(page)
                self.state = self.items.isEmpty && !self.hasMore ? .empty : .loaded
                self.footer = self.items.isEmpty && self.hasMore ? .more : .none
            } catch {
                self.state = Task.isCancelled ? .idle : .failed(error.userMessage)
            }
        }
    }

    func loadNextIfNeeded(currentID: Item.ID) async {
        guard state == .loaded, hasMore, footer == .none else { return }
        guard items.suffix(prefetchDistance).contains(where: { $0.id == currentID }) else { return }
        await loadNextPage()
    }

    func retryNextPage() async {
        guard state == .loaded, hasMore, footer != .loading else { return }
        await loadNextPage()
    }

    func cancel() {
        firstPageTask.cancel()
        nextPageTask.cancel()
    }

    private func loadNextPage() async {
        await nextPageTask.run {
            self.footer = .loading
            do {
                let oldCount = self.items.count
                let page = try await self.fetch(self.nextPage)
                try Task.checkCancellation()
                self.append(page)
                self.footer = self.items.count == oldCount && self.hasMore ? .more : .none
                if self.items.isEmpty && !self.hasMore { self.state = .empty }
            } catch {
                self.footer = Task.isCancelled ? .none : .retry
            }
        }
    }

    private func append(_ page: Page<Item>) {
        items.append(contentsOf: page.items.filter { knownIDs.insert($0.id).inserted })
        nextPage = max(nextPage, page.page) + 1
        hasMore = nextPage <= page.totalPages
    }
}
