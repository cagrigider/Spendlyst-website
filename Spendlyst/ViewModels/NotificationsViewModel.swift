//
//  NotificationsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine

enum NotificationFilter: String, CaseIterable {
    case all = "all"
    case alerts = "alerts"
    case reminders = "reminders"
    case tips = "tips"
    
    var displayName: String {
        switch self {
        case .all: return "notifications.filter.all".localized
        case .alerts: return "notifications.filter.alerts".localized
        case .reminders: return "notifications.filter.reminders".localized
        case .tips: return "notifications.filter.tips".localized
        }
    }
}

@MainActor
class NotificationsViewModel: ObservableObject {
    @Published var notifications: [NotificationItem] = []
    @Published var selectedFilter: NotificationFilter = .all
    
    init() {
        seed()
    }
    
    func seed() {
        let now = Date()
        let calendar = Calendar.current
        
        notifications = [
            NotificationItem(
                title: "notifications.budgetAlmostReached.title".localized,
                description: "notifications.budgetAlmostReached.description".localized,
                type: .alert,
                date: calendar.date(byAdding: .minute, value: -5, to: now)!,
                isRead: false
            ),
            NotificationItem(
                title: "notifications.billDueSoon.title".localized,
                description: "notifications.billDueSoon.description".localized,
                type: .reminder,
                date: calendar.date(byAdding: .day, value: -1, to: now)!,
                isRead: true
            ),
            NotificationItem(
                title: "notifications.savingsOpportunity.title".localized,
                description: "notifications.savingsOpportunity.description".localized,
                type: .tip,
                date: calendar.date(byAdding: .day, value: -2, to: now)!,
                isRead: false
            ),
            NotificationItem(
                title: "notifications.unusualSpending.title".localized,
                description: "notifications.unusualSpending.description".localized,
                type: .alert,
                date: calendar.date(byAdding: .day, value: -10, to: now)!,
                isRead: true
            ),
            NotificationItem(
                title: "notifications.rentPaymentDue.title".localized,
                description: "notifications.rentPaymentDue.description".localized,
                type: .reminder,
                date: calendar.date(byAdding: .day, value: -11, to: now)!,
                isRead: true
            )
        ]
    }
    
    var filteredNotifications: [NotificationItem] {
        switch selectedFilter {
        case .all:
            return notifications
        case .alerts:
            return notifications.filter { $0.type == .alert }
        case .reminders:
            return notifications.filter { $0.type == .reminder }
        case .tips:
            return notifications.filter { $0.type == .tip }
        }
    }
    
    func markAsRead(_ notification: NotificationItem) {
        if let index = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[index].isRead = true
        }
    }
    
    func delete(_ notification: NotificationItem) {
        notifications.removeAll { $0.id == notification.id }
    }
}

