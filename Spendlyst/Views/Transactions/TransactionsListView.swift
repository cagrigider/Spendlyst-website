//
//  TransactionsListView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct TransactionsListView: View {
    @StateObject private var viewModel = TransactionsViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    headerView
                    listView
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "transactions.search.placeholder".localized)
            .onReceive(NotificationCenter.default.publisher(for: .applyCategoryFilter)) { notification in
                if let category = notification.object as? String {
                    viewModel.selectedCategory = category
                }
            }
        }
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            HStack {
                Text("transactions.title".localized)
                    .font(.spendlystTitle)
                    .foregroundColor(.spendlystTextPrimary)
                Spacer()
                Button(action: { showFilter = true }) { Image(systemName: "line.3.horizontal.decrease.circle") }
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.spendlystTextPrimary)
            }
            Text("transactions.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .padding(.horizontal, Constants.Padding.l)
        .padding(.vertical, Constants.Padding.m)
    }
    
    @State private var showFilter: Bool = false
    
    private var listView: some View {
        ScrollView {
            VStack(spacing: Constants.Spacing.m) {
                ForEach(Array(viewModel.groupedSections.enumerated()), id: \.offset) { _, section in
                    sectionView(title: section.title, items: section.items)
                }
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.bottom, Constants.Padding.xl)
        }
        .sheet(isPresented: $showFilter) {
            TransactionsFilterView(
                selectedCategory: $viewModel.selectedCategory,
                selectedPaymentMethod: $viewModel.selectedPaymentMethod,
                selectedTransactionKind: $viewModel.selectedTransactionKind,
                categories: viewModel.availableCategories,
                paymentMethods: viewModel.availablePaymentMethods
            )
            .presentationDetents([.medium])
        }
    }
    
    private func sectionView(title: String, items: [TransactionItem]) -> some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text(title)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextSecondary)
                .padding(.vertical, Constants.Padding.s)
            VStack(spacing: Constants.Spacing.s) {
                ForEach(items) { tx in
                    rowView(tx)
                }
            }
        }
    }
    
    private func rowView(_ tx: TransactionItem) -> some View {
        NavigationLink {
            TransactionDetailsView(viewModel: TransactionDetailsViewModel(item: tx))
        } label: {
            HStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle()
                    .fill((tx.kind == .income ? Color.green : Color.red).opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: tx.kind == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .foregroundColor(tx.kind == .income ? .green : .red)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(tx.name)
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystTextPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Text(tx.category ?? "")
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text((tx.kind == .income ? "+" : "-") + tx.amount.formatted())
                    .font(.spendlystSubheadline)
                    .foregroundColor(tx.kind == .income ? .green : .red)
                Text(tx.date, style: .time)
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
            }
            .padding()
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.l)
            .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                    radius: Constants.Shadow.cardRadius,
                    x: 0, y: Constants.Shadow.cardY)
        }
    }
}

#Preview {
    TransactionsListView()
}
