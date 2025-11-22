//
//  CategoriesManagementView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct CategoriesManagementView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = CategoriesViewModel()
    @StateObject private var storeService = StoreKitService.shared
    @State private var showProUpgrade = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                
                if viewModel.categories.isEmpty {
                    // Show empty state
                    EmptyStateView(
                        icon: "folder.fill",
                        title: "emptyState.categories.title".localized,
                        message: "emptyState.categories.message".localized,
                        actionTitle: "emptyState.categories.action".localized,
                        action: { 
                            if storeService.canCreateCustomCategories() {
                                viewModel.startAdding()
                            } else {
                                showProUpgrade = true
                            }
                        }
                    )
                } else {
                    categoriesList
                }
            }
            .navigationTitle("categories.title".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { 
                        if storeService.canCreateCustomCategories() {
                            viewModel.startAdding()
                        } else {
                            showProUpgrade = true
                        }
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.spendlystPrimary))
                    }
                }
            }
            .sheet(isPresented: $showProUpgrade) {
                ProUpgradeView()
            }
            .sheet(isPresented: $viewModel.isPresentingEditor) {
                AddCategoryView(viewModel: viewModel)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
        }
    }
    
    private var categoriesList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Spacing.m) {
                headerSection
                categoryRows
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.vertical, Constants.Padding.m)
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text("categories.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .padding(.bottom, Constants.Padding.xs)
    }
    
    private var categoryRows: some View {
        ForEach(viewModel.categories) { category in
            CategoryRowView(category: category) {
                viewModel.startEditing(category: category)
            }
        }
    }
}

#Preview {
    CategoriesManagementView()
}

