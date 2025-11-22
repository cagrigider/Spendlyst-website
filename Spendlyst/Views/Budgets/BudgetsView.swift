//
//  BudgetsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct BudgetsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = BudgetsViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                budgetsList
            }
            .navigationTitle("budgets.title".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { viewModel.startAdding() }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.spendlystPrimary))
                    }
                }
            }
            .sheet(isPresented: $viewModel.isPresentingEditor) {
                AddBudgetView(viewModel: viewModel)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
            .onReceive(NotificationCenter.default.publisher(for: .categoriesDidChange)) { _ in
                // Refresh categories when they change
                viewModel.loadData()
            }
        }
    }
    
    private var budgetsList: some View {
        List {
            Section {
                headerSection
            }
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 0, leading: Constants.Padding.l, bottom: 0, trailing: Constants.Padding.l))
            
            ForEach(viewModel.groupedBudgets, id: \.status) { group in
                Section {
                    ForEach(group.budgets) { budget in
                        BudgetCardView(budget: budget, viewModel: viewModel)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 0, leading: Constants.Padding.l, bottom: Constants.Spacing.m, trailing: Constants.Padding.l))
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.deleteBudget(budget)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    BudgetGroupHeader(group: group)
                        .listRowInsets(EdgeInsets(top: 0, leading: Constants.Padding.l, bottom: Constants.Spacing.s, trailing: Constants.Padding.l))
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text("budgets.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .padding(.vertical, Constants.Padding.m)
    }
    
    // Deprecated: budgetGroups and private headerSection were replaced by List logic
}

struct BudgetGroupHeader: View {
    let group: BudgetsViewModel.BudgetGroup
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text(sectionTitle)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            Text(summaryText)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
        }
        .padding(.top, Constants.Spacing.m)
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
}

#Preview {
    BudgetsView()
}
