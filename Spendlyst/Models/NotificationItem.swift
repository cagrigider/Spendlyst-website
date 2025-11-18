//
//  NotificationItem.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import Foundation

enum NotificationType: String, CaseIterable {
    case alert
    case reminder
    case tip
    
    var displayName: String {
        switch self {
        case .alert: return "notifications.filter.alerts".localized
        case .reminder: return "notifications.filter.reminders".localized
        case .tip: return "notifications.filter.tips".localized
        }
    }
}

struct NotificationItem: Identifiable, Equatable {
    let id: UUID
    var title: String
    var description: String
    var type: NotificationType
    var date: Date
    var isRead: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        type: NotificationType,
        date: Date = Date(),
        isRead: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.type = type
        self.date = date
        self.isRead = isRead
    }
    
    var formattedDate: String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDateInToday(date) {
            let minutesAgo = calendar.dateComponents([.minute], from: date, to: now).minute ?? 0
            if minutesAgo < 60 {
                return "\(minutesAgo)m ago"
            } else {
                let hoursAgo = calendar.dateComponents([.hour], from: date, to: now).hour ?? 0
                return "\(hoursAgo)h ago"
            }
        } else if calendar.isDateInYesterday(date) {
            return "notifications.date.yesterday".localized
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
    }
}

