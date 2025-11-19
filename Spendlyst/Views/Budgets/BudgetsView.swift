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
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Spacing.l) {
                headerSection
                budgetGroups
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.vertical, Constants.Padding.m)
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text("budgets.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .padding(.bottom, Constants.Padding.xs)
    }
    
    private var budgetGroups: some View {
        ForEach(viewModel.groupedBudgets, id: \.status) { group in
            BudgetGroupSection(group: group, viewModel: viewModel)
        }
    }
}

#Preview {
    BudgetsView()
}
