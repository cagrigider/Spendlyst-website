//
//  OnboardingViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Testing
@testable import Spendlyst

@Suite("OnboardingViewModel Tests")
struct OnboardingViewModelTests {
    
    // MARK: - Initial State Tests
    
    @Test("Initial state should have currentPage set to 0")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            #expect(viewModel.currentPage == 0)
        }
    }
    
    // MARK: - Current Page Tests
    
    @Test("Current page should be settable")
    func testCurrentPageIsSettable() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            viewModel.currentPage = 1
            #expect(viewModel.currentPage == 1)
            
            viewModel.currentPage = 2
            #expect(viewModel.currentPage == 2)
            
            viewModel.currentPage = 0
            #expect(viewModel.currentPage == 0)
        }
    }
    
    @Test("Current page should handle negative values")
    func testCurrentPageHandlesNegativeValues() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            viewModel.currentPage = -1
            #expect(viewModel.currentPage == -1)
        }
    }
    
    @Test("Current page should handle large values")
    func testCurrentPageHandlesLargeValues() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            viewModel.currentPage = 100
            #expect(viewModel.currentPage == 100)
        }
    }
    
    // MARK: - Handler Methods Tests
    
    @Test("Handle get started should not throw error")
    func testHandleGetStarted() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            // Should not throw or crash
            viewModel.handleGetStarted()
            
            // Verify state is unchanged (handlers delegate to coordinator)
            #expect(viewModel.currentPage == 0)
        }
    }
    
    @Test("Handle log in should not throw error")
    func testHandleLogIn() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            // Should not throw or crash
            viewModel.handleLogIn()
            
            // Verify state is unchanged (handlers delegate to coordinator)
            #expect(viewModel.currentPage == 0)
        }
    }
    
    // MARK: - State Persistence Tests
    
    @Test("ViewModel should maintain state across method calls")
    func testStatePersistence() async {
        await MainActor.run {
            let viewModel = OnboardingViewModel()
            
            viewModel.currentPage = 2
            viewModel.handleGetStarted()
            viewModel.handleLogIn()
            
            #expect(viewModel.currentPage == 2)
        }
    }
}

