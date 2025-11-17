//
//  CategoriesManagementView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct CategoriesManagementView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = CategoriesViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                categoriesList
            }
            .navigationTitle("categories.title".localized)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.spendlystTextPrimary)
                    }
                }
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
                AddCategoryView(viewModel: viewModel)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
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

