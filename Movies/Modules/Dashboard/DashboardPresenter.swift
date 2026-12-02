//
//  DashboardPresenter.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Foundation
import Observation

@MainActor @Observable
final class DashboardPresenter {
    var searchText = ""
    private(set) var activeQuery = ""
    private var paginator: Paginator<MovieRowData>
    @ObservationIgnored @Inject private var interactor: DashboardInteracting
    private let router: any Routing

    init(interactor: (any DashboardInteracting)? = nil, router: any Routing) {
        let dependency = Inject<any DashboardInteracting>(interactor)
        _interactor = dependency
        let interactor = dependency.wrappedValue
        self.router = router
        self.paginator = Self.makePaginator(interactor: interactor, query: "")
    }

    var normalizedQuery: String { searchText.trimmingCharacters(in: .whitespacesAndNewlines) }
    var state: LoadState { paginator.state }
    var footer: PaginationFooter { paginator.footer }
    var rows: [MovieRowData] { paginator.items }
    var emptyMessage: String { activeQuery.isEmpty ? "No movies available" : "No movies found" }

    func searchChanged(to query: String) async {
        guard !Task.isCancelled, query == normalizedQuery else { return }
        if query != activeQuery {
            paginator.cancel()
            activeQuery = query
            paginator = Self.makePaginator(interactor: interactor, query: query)
            if !query.isEmpty {
                do { try await Task.sleep(for: .milliseconds(350)) }
                catch { return }
            }
        }
        guard !Task.isCancelled, query == activeQuery, query == normalizedQuery else { return }
        await paginator.loadFirstPage()
    }

    func load() async { await paginator.loadFirstPage() }

    func refresh() async {
        let query = normalizedQuery
        paginator.cancel()
        activeQuery = query
        paginator = Self.makePaginator(interactor: interactor, query: query)
        await paginator.loadFirstPage()
    }

    func willDisplay(_ id: Int) async { await paginator.loadNextIfNeeded(currentID: id) }
    func retryNextPage() async { await paginator.retryNextPage() }
    func didSelect(_ id: Int) { router.navigate(.screen(.detail(movieID: id))) }
    func didTapGenres() { router.navigate(.screen(.genres)) }
    func didTapFavorites() { router.navigate(.screen(.favorites)) }
    func didTapProfile() { router.navigate(.screen(.profile)) }

    private static func makePaginator(interactor: DashboardInteracting, query: String) -> Paginator<MovieRowData> {
        Paginator { page in try await interactor.fetchMovies(query: query, page: page).map(MovieRowData.init(movie:)) }
    }
}
