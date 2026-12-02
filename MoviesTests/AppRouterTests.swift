//
//  AppRouterTests.swift
//  Movies
//
//  Created by Anjar Harimurti on 02/12/26.
//

import Testing
@testable import Movies

@MainActor
struct AppRouterTests {
    @Test func pushesScreens() {
        let sut = AppRouter()
        sut.navigate(.screen(.detail(movieID: 1)))
        sut.navigate(.screen(.reviews(movieID: 1)))
        #expect(sut.path == [.detail(movieID: 1), .reviews(movieID: 1)])
    }

    @Test func ignoresDoubleTapOnSameScreen() {
        let sut = AppRouter()
        sut.navigate(.screen(.detail(movieID: 1)))
        sut.navigate(.screen(.detail(movieID: 1)))
        #expect(sut.path.count == 1)
    }

    @Test func backPopsOneScreen() {
        let sut = AppRouter()
        sut.navigate(.screen(.detail(movieID: 1)))
        sut.navigate(.screen(.reviews(movieID: 1)))
        sut.navigate(.back)
        #expect(sut.path == [.detail(movieID: 1)])
    }

    @Test func backOnEmptyPathDoesNothing() {
        let sut = AppRouter()
        sut.navigate(.back)
        #expect(sut.path.isEmpty)
    }

    @Test func backToRootClearsPath() {
        let sut = AppRouter()
        sut.navigate(.screen(.detail(movieID: 1)))
        sut.navigate(.backToRoot)
        #expect(sut.path.isEmpty)
    }
}
