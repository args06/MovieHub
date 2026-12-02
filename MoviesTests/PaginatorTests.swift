//
//  PaginatorTests.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Testing
@testable import Movies

@MainActor
struct PaginatorTests {
    private func makeSUT(_ source: FakeMoviePages) -> Paginator<Movie> {
        Paginator { page in try await source.fetch(page) }
    }

    @Test func loadsFirstPage() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 3))
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        #expect(sut.state == .loaded)
        #expect(sut.items.count == 20)
        #expect(sut.items.first?.id == 1)
    }

    @Test func loadsNextPageNearEnd() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 3))
        interactor.pages[2] = .success(Page(items: makeMovies(21...40), page: 2, totalPages: 3))
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        await sut.loadNextIfNeeded(currentID: 20)
        #expect(interactor.requestedPages == [1, 2])
        #expect(sut.items.count == 40)
    }

    @Test func doesNotLoadNextPageFarFromEnd() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 3))
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        await sut.loadNextIfNeeded(currentID: 1)
        #expect(interactor.requestedPages == [1])
    }

    @Test func stopsAtLastPage() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 1))
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        await sut.loadNextIfNeeded(currentID: 20)
        #expect(interactor.requestedPages == [1])
    }

    @Test func nextPageFailureKeepsItemsAndSetsRetryState() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 3))
        interactor.pages[2] = .failure(NetworkError.offline)
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        await sut.loadNextIfNeeded(currentID: 20)
        #expect(sut.state == .loaded)
        #expect(sut.items.count == 20)
        #expect(sut.footer == .retry)
        await sut.loadNextIfNeeded(currentID: 20) // no automatic retry loop
        #expect(interactor.requestedPages == [1, 2])
    }

    @Test func retryRecoversFromNextPageFailure() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 3))
        interactor.pages[2] = .failure(NetworkError.offline)
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        await sut.loadNextIfNeeded(currentID: 20)
        interactor.pages[2] = .success(Page(items: makeMovies(21...40), page: 2, totalPages: 3))
        await sut.retryNextPage()
        #expect(sut.items.count == 40)
        #expect(sut.footer == .none)
    }

    @Test func dropsDuplicateItemsAcrossPages() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: makeMovies(1...20), page: 1, totalPages: 2))
        interactor.pages[2] = .success(Page(items: makeMovies(20...39), page: 2, totalPages: 2))
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        await sut.loadNextIfNeeded(currentID: 20)
        #expect(sut.items.count == 39)
    }

    @Test func firstPageFailureThenRetrySucceeds() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .failure(NetworkError.offline)
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        #expect(sut.state == .failed(NetworkError.offline.userMessage))
        interactor.pages[1] = .success(Page(items: makeMovies(1...5), page: 1, totalPages: 1))
        await sut.loadFirstPage()
        #expect(sut.state == .loaded)
        #expect(sut.items.count == 5)
    }

    @Test func emptyFirstPageSetsEmptyState() async {
        let interactor = FakeMoviePages()
        interactor.pages[1] = .success(Page(items: [], page: 1, totalPages: 1))
        let sut = makeSUT(interactor)
        await sut.loadFirstPage()
        #expect(sut.state == .empty)
    }

    @Test func initialLoadSurvivesCallerCancellation() async {
        let gate = ControlledLoad<Page<Movie>>()
        let paginator = Paginator<Movie> { _ in await gate.fetch() }
        let original = Task { await paginator.loadFirstPage() }
        await gate.waitForRequest()
        original.cancel()
        let reopened = Task { await paginator.loadFirstPage() }
        await gate.finish(with: Page(items: makeMovies(1...2), page: 1, totalPages: 1))
        await original.value
        await reopened.value
        #expect(paginator.state == .loaded)
        #expect(paginator.items.count == 2)
        let requestCount = await gate.requests
        #expect(requestCount == 1)
    }

    @Test func nextPageSurvivesCallerCancellation() async {
        let gate = ControlledLoad<Page<Movie>>()
        let paginator = Paginator<Movie> { page in
            if page == 1 { return Page(items: makeMovies(1...2), page: 1, totalPages: 2) }
            return await gate.fetch()
        }
        await paginator.loadFirstPage()
        let prefetch = Task { await paginator.loadNextIfNeeded(currentID: 2) }
        await gate.waitForRequest()
        prefetch.cancel()
        await gate.finish(with: Page(items: makeMovies(3...4), page: 2, totalPages: 2))
        await prefetch.value
        #expect(paginator.items.map(\.id) == [1, 2, 3, 4])
        #expect(paginator.footer == .none)
    }

    @Test func duplicateOnlyPageOffersLoadMore() async {
        let paginator = Paginator<Movie> { page in
            let movies = page == 3 ? makeMovies(3...4) : makeMovies(1...2)
            return Page(items: movies, page: page, totalPages: 3)
        }
        await paginator.loadFirstPage()
        await paginator.loadNextIfNeeded(currentID: 2)
        #expect(paginator.footer == .more)
        await paginator.retryNextPage()
        #expect(paginator.items.map(\.id) == [1, 2, 3, 4])
        #expect(paginator.footer == .none)
    }

}
