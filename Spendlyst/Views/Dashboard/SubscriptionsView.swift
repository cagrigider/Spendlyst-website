//
//  SubscriptionsView.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import SwiftUI

struct SubscriptionsView: View {
    let candidates: [SubscriptionCandidate]
    var onConfirm: (SubscriptionCandidate) -> Void
    var onIgnore: (SubscriptionCandidate) -> Void
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Constants.Spacing.l) {
                        header
                        
                        if candidates.isEmpty {
                            emptyState
                        } else {
                            ForEach(candidates) { candidate in
                                subscriptionCard(candidate)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("subscriptions.title".localized)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("subscriptions.header".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            Text("subscriptions.description".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 48))
                .foregroundColor(.green)
            Text("subscriptions.empty.title".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
        }
        .padding(.top, 40)
    }
    
    private func subscriptionCard(_ candidate: SubscriptionCandidate) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(candidate.name)
                        .font(.spendlystHeadline)
                        .foregroundColor(.spendlystTextPrimary)
                    Text("\(candidate.frequency) • \(candidate.amount.formatted())")
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextSecondary)
                }
                Spacer()
                Circle()
                    .fill(Color.spendlystPrimary.opacity(0.1))
                    .frame(width: 40, height: 40)
                    .overlay(Image(systemName: "repeat").foregroundColor(.spendlystPrimary))
            }
            
            Divider()
            
            HStack {
                Button("subscriptions.action.ignore".localized) {
                    onIgnore(candidate)
                }
                .foregroundColor(.spendlystTextSecondary)
                .font(.spendlystCaption)
                
                Spacer()
                
                Button("subscriptions.action.confirm".localized) {
                    onConfirm(candidate)
                }
                .foregroundColor(.spendlystPrimary)
                .font(.spendlystSubheadline)
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
}
