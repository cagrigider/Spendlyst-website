//
//  NotificationsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct NotificationsView: View {
    @StateObject private var viewModel = NotificationsViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    headerSection
                    filterTabs
                    notificationsList
                }
            }
            .navigationTitle("notifications.title".localized)
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
            .onReceive(NotificationCenter.default.publisher(for: .transactionsDidChange)) { _ in
                viewModel.refresh()
            }
            .onReceive(NotificationCenter.default.publisher(for: .budgetsDidChange)) { _ in
                viewModel.refresh()
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text("notifications.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Constants.Padding.l)
        .padding(.top, Constants.Padding.s)
        .padding(.bottom, Constants.Padding.m)
    }
    
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Constants.Spacing.s) {
                ForEach(NotificationFilter.allCases, id: \.self) { filter in
                    filterTab(filter: filter)
                }
            }
            .padding(.horizontal, Constants.Padding.l)
        }
        .padding(.bottom, Constants.Padding.m)
    }
    
    private func filterTab(filter: NotificationFilter) -> some View {
        Button(action: {
            viewModel.selectedFilter = filter
        }) {
            Text(filter.displayName)
                .font(.spendlystSubheadline)
                .foregroundColor(viewModel.selectedFilter == filter ? .white : .spendlystTextPrimary)
                .padding(.horizontal, Constants.Padding.m)
                .padding(.vertical, Constants.Padding.s)
                .background(
                    Capsule()
                        .fill(viewModel.selectedFilter == filter ? Color.spendlystPrimary : Color.spendlystCardBackground)
                )
        }
    }
    
    private var notificationsList: some View {
        ScrollView {
            VStack(spacing: Constants.Spacing.m) {
                ForEach(viewModel.filteredNotifications) { notification in
                    NotificationCard(notification: notification, viewModel: viewModel)
                }
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.bottom, Constants.Padding.xl)
        }
    }
}

struct NotificationCard: View {
    let notification: NotificationItem
    @ObservedObject var viewModel: NotificationsViewModel
    
    private var iconColor: Color {
        switch notification.type {
        case .alert: return .spendlystCategoryCoral
        case .reminder: return .spendlystPrimary
        case .tip: return .spendlystAccent
        }
    }
    
    private var iconName: String {
        switch notification.type {
        case .alert: return "exclamationmark.circle.fill"
        case .reminder: return "calendar"
        case .tip: return "lightbulb.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: iconName)
                    .font(.system(size: Constants.IconSize.m, weight: .medium))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                Text(notification.title)
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystTextPrimary)
                Text(notification.description)
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: Constants.Spacing.xs) {
                Text(notification.formattedDate)
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
                if !notification.isRead {
                    Circle()
                        .fill(Color.spendlystPrimary)
                        .frame(width: 8, height: 8)
                }
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                radius: Constants.Shadow.cardRadius,
                x: 0, y: Constants.Shadow.cardY)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if !notification.isRead {
                Button(action: {
                    viewModel.markAsRead(notification)
                }) {
                    Label("notifications.markAsRead".localized, systemImage: "checkmark")
                }
                .tint(.spendlystPrimary)
            }
            Button(role: .destructive, action: {
                viewModel.delete(notification)
            }) {
                Label("notifications.delete".localized, systemImage: "trash")
            }
        }
    }
}

#Preview {
    NotificationsView()
}

