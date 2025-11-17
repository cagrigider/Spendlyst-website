//
//  BudgetGroupSection.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct BudgetGroupSection: View {
    let group: BudgetsViewModel.BudgetGroup
    let viewModel: BudgetsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            sectionHeader
            budgetCards
        }
    }

    private var sectionHeader: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text(sectionTitle)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            Text(summaryText)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
        }
    }

    private var sectionTitle: String {
        switch group.status {
        case .onTrack: return "budgets.section.onTrack".localized
        case .approachingLimit: return "budgets.section.approachingLimit".localized
        case .exceeded: return "budgets.section.exceeded".localized
        }
    }

    private var summaryText: String {
        switch group.status {
        case .onTrack:
            return String(format: "budgets.summary.allocatedLeft".localized,
                          group.totalAllocated.formatted(),
                          group.totalLeft.formatted())
        case .approachingLimit:
            return String(format: "budgets.summary.allocatedLeft".localized,
                          group.totalAllocated.formatted(),
                          group.totalLeft.formatted())
        case .exceeded:
            return String(format: "budgets.summary.allocatedOver".localized,
                          group.totalAllocated.formatted(),
                          group.totalOver.formatted())
        }
    }

    private var budgetCards: some View {
        ForEach(group.budgets) { budget in
            BudgetCardView(budget: budget, viewModel: viewModel)
        }
    }
}
