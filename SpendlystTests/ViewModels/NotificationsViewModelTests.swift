//
//  NotificationsViewModelTests.swift
//  SpendlystTests
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Testing
import Foundation
@testable import Spendlyst

@Suite("NotificationsViewModel Tests")
struct NotificationsViewModelTests {
    
    @Test("Initial state has seeded notifications")
    func testInitialState() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            #expect(viewModel.notifications.count > 0)
            #expect(viewModel.selectedFilter == .all)
        }
    }
    
    @Test("Filter all shows all notifications")
    func testFilterAll() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            viewModel.selectedFilter = .all
            let filtered = viewModel.filteredNotifications
            #expect(filtered.count == viewModel.notifications.count)
        }
    }
    
    @Test("Filter alerts shows only alerts")
    func testFilterAlerts() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            viewModel.selectedFilter = .alerts
            let filtered = viewModel.filteredNotifications
            for notification in filtered {
                #expect(notification.type == .alert)
            }
        }
    }
    
    @Test("Filter reminders shows only reminders")
    func testFilterReminders() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            viewModel.selectedFilter = .reminders
            let filtered = viewModel.filteredNotifications
            for notification in filtered {
                #expect(notification.type == .reminder)
            }
        }
    }
    
    @Test("Filter tips shows only tips")
    func testFilterTips() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            viewModel.selectedFilter = .tips
            let filtered = viewModel.filteredNotifications
            for notification in filtered {
                #expect(notification.type == .tip)
            }
        }
    }
    
    @Test("Mark as read updates notification")
    func testMarkAsRead() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            guard let unreadNotification = viewModel.notifications.first(where: { !$0.isRead }) else {
                return // No unread notifications to test
            }
            viewModel.markAsRead(unreadNotification)
            let updated = viewModel.notifications.first(where: { $0.id == unreadNotification.id })
            #expect(updated?.isRead == true)
        }
    }
    
    @Test("Delete removes notification")
    func testDelete() async {
        await MainActor.run {
            let viewModel = NotificationsViewModel()
            let initialCount = viewModel.notifications.count
            let notificationToDelete = viewModel.notifications.first!
            viewModel.delete(notificationToDelete)
            #expect(viewModel.notifications.count == initialCount - 1)
            #expect(viewModel.notifications.contains(where: { $0.id == notificationToDelete.id }) == false)
        }
    }
}

