//
//  EmptyStateView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: Constants.Spacing.l) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(Color.spendlystPrimary.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: icon)
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.spendlystPrimary)
            }
            
            // Text content
            VStack(spacing: Constants.Spacing.s) {
                Text(title)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                    .multilineTextAlignment(.center)
                
                Text(message)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Constants.Padding.xl)
            }
            
            // Action button
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, Constants.Padding.l)
                        .padding(.vertical, Constants.Padding.m)
                        .background(Color.spendlystPrimary)
                        .cornerRadius(Constants.CornerRadius.m)
                }
                .padding(.top, Constants.Padding.m)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.spendlystBackground)
    }
}

#Preview {
    EmptyStateView(
        icon: "tray.fill",
        title: "No Transactions Yet",
        message: "Start tracking your expenses by adding your first transaction.",
        actionTitle: "Add Transaction",
        action: {}
    )
}


