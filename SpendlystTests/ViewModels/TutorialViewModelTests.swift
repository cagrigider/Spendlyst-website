//
//  TutorialViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Testing
import Foundation
@testable import Spendlyst

@Suite("TutorialViewModel Tests")
struct TutorialViewModelTests {
    
    @Test("Initial state starts at page 0")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            #expect(viewModel.currentPage == 0)
            #expect(viewModel.totalPages > 0)
        }
    }
    
    @Test("Next page increments current page")
    func testNextPage() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            let initialPage = viewModel.currentPage
            viewModel.nextPage()
            #expect(viewModel.currentPage == initialPage + 1)
        }
    }
    
    @Test("Next page does not exceed total pages")
    func testNextPageLimit() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            for _ in 0..<viewModel.totalPages + 5 {
                viewModel.nextPage()
            }
            #expect(viewModel.currentPage < viewModel.totalPages)
        }
    }
    
    @Test("Previous page decrements current page")
    func testPreviousPage() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            viewModel.nextPage()
            let pageAfterNext = viewModel.currentPage
            viewModel.previousPage()
            #expect(viewModel.currentPage == pageAfterNext - 1)
        }
    }
    
    @Test("Previous page does not go below 0")
    func testPreviousPageLimit() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            viewModel.previousPage()
            #expect(viewModel.currentPage >= 0)
        }
    }
    
    @Test("Is last page returns true on last page")
    func testIsLastPage() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            for _ in 0..<viewModel.totalPages - 1 {
                viewModel.nextPage()
            }
            #expect(viewModel.isLastPage == true)
        }
    }
    
    @Test("Is last page returns false when not on last page")
    func testIsNotLastPage() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            #expect(viewModel.isLastPage == false)
        }
    }
    
    @Test("Skip marks tutorial as completed")
    func testSkip() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            viewModel.skip()
            let isCompleted = UserDefaults.standard.bool(forKey: "tutorialCompleted")
            #expect(isCompleted == true)
            // Clean up
            UserDefaults.standard.removeObject(forKey: "tutorialCompleted")
        }
    }
    
    @Test("Complete marks tutorial as completed")
    func testComplete() async {
        await MainActor.run {
            let viewModel = TutorialViewModel()
            viewModel.complete()
            let isCompleted = UserDefaults.standard.bool(forKey: "tutorialCompleted")
            #expect(isCompleted == true)
            // Clean up
            UserDefaults.standard.removeObject(forKey: "tutorialCompleted")
        }
    }
}

