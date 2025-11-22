//
//  NotificationsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation
import Combine
import SwiftData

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
    
    var persistenceService: PersistenceService?
    private let insightsService = InsightsService.shared
    
    init(persistenceService: PersistenceService? = nil) {
        self.persistenceService = persistenceService
        if persistenceService != nil {
            loadNotifications()
        }
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            loadNotifications()
        }
    }
    
    func loadNotifications() {
        guard let persistenceService = persistenceService else { return }
        
        var generatedNotifications: [NotificationItem] = []
        let calendar = Calendar.current
        let now = Date()
        
        // Load real data
        let transactions = persistenceService.fetchTransactions()
        let budgets = persistenceService.fetchBudgets()
        
        // Generate insights
        let insights = insightsService.generateInsights(
            transactions: transactions,
            budgets: budgets,
            persistenceService: persistenceService
        )
        
        // Convert insights to notifications
        for (index, insight) in insights.enumerated() {
            let notificationType: NotificationType
            switch insight.type {
            case .budgetAlert, .unusualPattern:
                notificationType = .alert
            case .spendingTrend, .categoryAnalysis:
                notificationType = .tip
            case .savingsOpportunity:
                notificationType = .tip
            }
            
            // Set date based on priority and index (most recent for high priority)
            let minutesAgo: Int
            switch insight.priority {
            case .high:
                minutesAgo = 5 + (index * 2) // Very recent
            case .medium:
                minutesAgo = 60 + (index * 30) // Within last few hours
            case .low:
                minutesAgo = 1440 + (index * 60) // Within last few days
            }
            
            let notificationDate = calendar.date(byAdding: .minute, value: -minutesAgo, to: now) ?? now
            
            generatedNotifications.append(NotificationItem(
                title: insight.title,
                description: insight.description,
                type: notificationType,
                date: notificationDate,
                isRead: insight.priority == .low // Low priority insights start as read
            ))
        }
        
        // Generate recurring bill reminders
        let recurringBills = generateRecurringBillReminders(transactions: transactions, now: now)
        generatedNotifications.append(contentsOf: recurringBills)
        
        // Sort by date (most recent first)
        notifications = generatedNotifications.sorted { $0.date > $1.date }
    }
    
    private func generateRecurringBillReminders(transactions: [Transaction], now: Date) -> [NotificationItem] {
        var reminders: [NotificationItem] = []
        let calendar = Calendar.current
        
        // Group recurring transactions by name
        let recurringTransactions = transactions.filter { $0.isRecurring && $0.transactionKind == .expense }
        let grouped = Dictionary(grouping: recurringTransactions) { $0.name }
        
        for (name, transactions) in grouped {
            guard transactions.count >= 2 else { continue }
            
            // Sort by date
            let sorted = transactions.sorted { $0.date < $1.date }
            
            // Calculate average interval
            var intervals: [TimeInterval] = []
            for i in 0..<(sorted.count - 1) {
                let interval = sorted[i+1].date.timeIntervalSince(sorted[i].date)
                intervals.append(interval)
            }
            
            guard let avgInterval = intervals.first else { continue }
            let avgDays = avgInterval / 86400.0
            
            // Find last transaction
            guard let lastTransaction = sorted.last else { continue }
            let daysSinceLast = calendar.dateComponents([.day], from: lastTransaction.date, to: now).day ?? 0
            
            // If it's close to due date (within 3 days of average interval)
            if daysSinceLast >= Int(avgDays) - 3 && daysSinceLast <= Int(avgDays) + 1 {
                let daysUntilDue = max(0, Int(avgDays) - daysSinceLast)
                let amount = Money(abs(lastTransaction.amount))
                
                if daysUntilDue == 0 {
                    reminders.append(NotificationItem(
                        title: "notifications.bill.dueToday.title".localized,
                        description: String(format: "notifications.bill.dueToday.description".localized, name, amount.formatted()),
                        type: .reminder,
                        date: calendar.date(byAdding: .hour, value: -2, to: now) ?? now,
                        isRead: false
                    ))
                } else if daysUntilDue <= 3 {
                    let daySuffix = daysUntilDue == 1 ? "" : "s"
                    reminders.append(NotificationItem(
                        title: "notifications.bill.dueSoon.title".localized,
                        description: String(format: "notifications.bill.dueSoon.description".localized, name, amount.formatted(), daysUntilDue, daySuffix),
                        type: .reminder,
                        date: calendar.date(byAdding: .hour, value: -1, to: now) ?? now,
                        isRead: false
                    ))
                }
            }
        }
        
        return reminders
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
    
    func refresh() {
        loadNotifications()
    }
}

