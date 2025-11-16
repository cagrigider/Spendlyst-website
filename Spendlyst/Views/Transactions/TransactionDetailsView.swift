//
//  TransactionDetailsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct TransactionDetailsView: View {
    @StateObject var viewModel: TransactionDetailsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showEditSheet: Bool = false
    
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: Constants.Spacing.l) {
                    summaryCard
                    detailsList
                    actions
                }
                .padding(.horizontal, Constants.Padding.l)
                .padding(.vertical, Constants.Padding.l)
            }
        }
        .navigationTitle("txDetails.title".localized)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var summaryCard: some View {
        VStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle().fill(Color.spendlystPrimary.opacity(0.12)).frame(width: 72, height: 72)
                Image(systemName: iconName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.spendlystPrimary)
            }
            Text(viewModel.titleText)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            Text(viewModel.formattedAmount)
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(viewModel.amountColorIsIncome ? .green : .red)
            Text(viewModel.formattedDateTime)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Constants.Padding.l)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var detailsList: some View {
        VStack(spacing: Constants.Spacing.s) {
            if !viewModel.amountColorIsIncome { // hide when income
                detailRow(icon: "creditcard", title: "txDetails.paymentMethod".localized, value: viewModel.item.paymentMethod ?? "txDetails.unknown".localized)
            }
            detailRow(icon: "tag", title: "txDetails.category".localized, value: viewModel.item.category ?? "txDetails.unknown".localized, showsChevron: true)
            detailRow(icon: "calendar", title: "txDetails.dateTime".localized, value: viewModel.formattedDateTime)
            
            VStack(alignment: .leading, spacing: Constants.Spacing.s) {
                HStack(spacing: Constants.Spacing.m) {
                    ZStack {
                        Circle().fill(Color.spendlystPrimary.opacity(0.12)).frame(width: 44, height: 44)
                        Image(systemName: "doc.text").foregroundColor(.spendlystPrimary)
                    }
                    Text("txDetails.notes".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    Spacer()
                }
                if !viewModel.item.name.isEmpty {
                    Text(viewModel.item.name)
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystTextSecondary)
                        .padding(.horizontal, Constants.Padding.l + Constants.Padding.m) // indent to align with rows
                }
            }
            .padding()
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.l)
            .shadow(
                color: .black.opacity(Constants.Shadow.cardOpacity),
                radius: Constants.Shadow.cardRadius,
                x: 0,
                y: Constants.Shadow.cardY
            )
        }
    }
    
    private var iconName: String {
        // choose icon based on category/kind with sensible defaults
        let category = (viewModel.item.category ?? "").lowercased()
        if category.contains("food") { return "fork.knife" }
        if category.contains("transport") { return "bus" }
        if category.contains("bill") { return "doc.text" }
        if category.contains("shop") { return "bag" }
        if category.contains("health") { return "heart" }
        if category.contains("entertain") { return "film" }
        if viewModel.item.kind == .income { return "arrow.down.circle.fill" }
        return "arrow.up.circle.fill"
    }
    
    private func detailRow(icon: String, title: String, value: String, showsChevron: Bool = false) -> some View {
        let rowContent = HStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle().fill(Color.spendlystPrimary.opacity(0.12)).frame(width: 44, height: 44)
                Image(systemName: icon).foregroundColor(.spendlystPrimary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.spendlystSubheadline).foregroundColor(.spendlystTextPrimary)
            }
            Spacer()
            Text(value).font(.spendlystBody).foregroundColor(.spendlystTextSecondary)
            if showsChevron { Image(systemName: "chevron.right").foregroundColor(.spendlystTextSecondary) }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
        
        if showsChevron, let category = viewModel.item.category {
            return AnyView(Button(action: {
                NotificationCenter.default.post(name: .applyCategoryFilter, object: category)
                dismiss()
            }) { rowContent })
        } else {
            return AnyView(rowContent)
        }
    }
    
    private var actions: some View {
        VStack(spacing: Constants.Spacing.m) {
            Button(action: { showEditSheet = true }) {
                HStack {
                    Image(systemName: "pencil")
                    Text("txDetails.edit".localized)
                }
                .font(.spendlystHeadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: Constants.ButtonHeight.large)
                .background(Color.spendlystPrimary)
                .cornerRadius(Constants.CornerRadius.l)
            }
            .sheet(isPresented: $showEditSheet) {
                AddTransactionView()
            }
            HStack(spacing: Constants.Spacing.m) {
                Button(action: {}) {
                    HStack { Image(systemName: "trash"); Text("txDetails.delete".localized) }
                        .font(.spendlystBody)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.ButtonHeight.medium)
                        .background(Color.red)
                        .cornerRadius(Constants.CornerRadius.m)
                }
                Button(action: {}) {
                    HStack { Image(systemName: "square.and.arrow.up"); Text("txDetails.share".localized) }
                        .font(.spendlystBody)
                        .foregroundColor(.spendlystTextPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: Constants.ButtonHeight.medium)
                        .background(Color.spendlystCardBackground)
                        .cornerRadius(Constants.CornerRadius.m)
                        .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.m).stroke(Color.spendlystDivider, lineWidth: 1))
                }
            }
        }
    }
}

#Preview {
    TransactionDetailsView(
        viewModel: TransactionDetailsViewModel(
            item: TransactionItem(
                name: "Weekly Groceries",
                amount: Money(78.50),
                date: Date(),
                kind: .expense,
                category: "Groceries",
                paymentMethod: "Credit Card"
            )
        )
    )
}
