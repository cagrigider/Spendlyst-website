//
//  TransactionsListView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct TransactionsListView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = TransactionsViewModel()
    @State private var showAddTransaction: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                
                if viewModel.items.isEmpty && viewModel.searchText.isEmpty {
                    // Show empty state only when no transactions and no search
                    EmptyStateView(
                        icon: "doc.text.fill",
                        title: "emptyState.transactions.title".localized,
                        message: "emptyState.transactions.message".localized,
                        actionTitle: "emptyState.transactions.action".localized,
                        action: { showAddTransaction = true }
                    )
                } else {
                    VStack(spacing: 0) {
                        headerView
                        listView
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "transactions.search.placeholder".localized)
            .onReceive(NotificationCenter.default.publisher(for: .applyCategoryFilter)) { notification in
                if let category = notification.object as? String {
                    viewModel.selectedCategory = category
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .transactionsDidChange)) { _ in
                // Refresh transactions when they change
                viewModel.refresh()
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionView()
            }
            .onAppear {
                viewModel.setModelContext(modelContext)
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
            TransactionDetailsView(
                viewModel: TransactionDetailsViewModel(
                    item: tx,
                    transaction: viewModel.getTransaction(for: tx)
                )
            )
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
                Text(formattedAmount(for: tx))
                    .font(.spendlystSubheadline)
                    .foregroundColor(tx.kind == .income ? .green : .red)
                Text(formattedDate(for: tx.date))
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
    
    private func formattedAmount(for tx: TransactionItem) -> String {
        // For expenses, the amount might already be negative, so use absolute value
        // For income, show with + prefix
        if tx.kind == .income {
            return "+\(tx.amount.formatted())"
        } else {
            // Use absolute value to avoid double negative
            let absAmount = Money(abs(tx.amount.amount), currencyCode: tx.amount.currencyCode)
            return "-\(absAmount.formatted())"
        }
    }
    
    private func formattedDate(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            // Show time for today's transactions
            return date.formatted(date: .omitted, time: .shortened)
        } else {
            // Show date only for older transactions
            return date.formatted(date: .abbreviated, time: .omitted)
        }
    }
}

#Preview {
    TransactionsListView()
}
