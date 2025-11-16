//
//  AddTransactionView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddTransactionViewModel()
    // Using Apple's default compact pickers inline (no sheets)
    
    private struct CategoryItemUI: Identifiable {
        let id = UUID()
        let name: String
        let systemIcon: String
    }
    
    private let categories: [CategoryItemUI] = [
        .init(name: "Food", systemIcon: "fork.knife"),
        .init(name: "Transport", systemIcon: "bus"),
        .init(name: "Bills", systemIcon: "doc.text"),
        .init(name: "Shopping", systemIcon: "bag"),
        .init(name: "Health", systemIcon: "heart"),
        .init(name: "Entertainment", systemIcon: "film"),
        .init(name: "Other", systemIcon: "dollarsign")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Constants.Spacing.m) {
                        typeToggle
                        amountInput
                        categoryGrid
                        dateTimeInputs
                        noteInput
                    }
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.m)
                }
            }
            .navigationTitle("addTransaction.title".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("addTransaction.save.nav".localized) {
                        if let _ = viewModel.save() { dismiss() }
                    }
                    .disabled(!viewModel.isFormValid)
                }
            }
        }
    }
    
    private var typeToggle: some View {
        Picker("", selection: $viewModel.isExpense) {
            Text("addTransaction.type.expense".localized).tag(true)
            Text("addTransaction.type.income".localized).tag(false)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, Constants.Padding.s)
    }
    
    private var amountInput: some View {
        VStack(spacing: Constants.Spacing.s) {
            Text("addTransaction.amount".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextSecondary)
            TextField("0.00", text: $viewModel.amountText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .font(.system(size: 44, weight: .bold))
                .foregroundColor(viewModel.isExpense ? Color.red : Color.green)
                .tint(.spendlystPrimary)
                .padding(.vertical, Constants.Padding.s)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Constants.Padding.s)
    }
    
    private var categoryGrid: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("addTransaction.category".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.Spacing.m) {
                    ForEach(categories) { item in
                        Button(action: { viewModel.category = item.name }) {
                            VStack(spacing: Constants.Spacing.xs) {
                                ZStack {
                                    Circle()
                                        .fill(viewModel.category == item.name ? Color.white.opacity(0.2) : Color.spendlystPrimary.opacity(0.12))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: item.systemIcon.isEmpty ? "dollarsign" : item.systemIcon)
                                        .font(.system(size: Constants.IconSize.m, weight: .semibold))
                                        .foregroundColor(viewModel.category == item.name ? .white : .spendlystPrimary)
                                }
                                Text(item.name.localized)
                                    .font(.spendlystCaption)
                                    .foregroundColor(viewModel.category == item.name ? .white : .spendlystTextPrimary)
                            }
                            .padding(.horizontal, Constants.Padding.m)
                            .padding(.vertical, Constants.Padding.s)
                            .background(viewModel.category == item.name ? Color.spendlystPrimary : Color.spendlystCardBackground)
                            .cornerRadius(Constants.CornerRadius.m)
                            .overlay(
                                RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                                    .stroke(Color.spendlystDivider, lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.vertical, Constants.Padding.xs)
            }
        }
    }
    
    private var dateTimeInputs: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            HStack(spacing: Constants.Spacing.m) {
                VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                    Text("addTransaction.date".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    DatePicker("", selection: $viewModel.date, in: ...Date(), displayedComponents: [.date])
                        .datePickerStyle(.compact)
                        .labelsHidden()
                }

                Spacer()

                VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                    Text("addTransaction.time".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    DatePicker("", selection: $viewModel.time, displayedComponents: [.hourAndMinute])
                        .datePickerStyle(.compact)
                        .labelsHidden()
                }
            }
        }
    }
    
    private var noteInput: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("addTransaction.note".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            TextEditor(text: $viewModel.note)
                .font(.spendlystCaption)
                .frame(minHeight: 100)
                .padding(.horizontal, Constants.Padding.s)
                .padding(.vertical, Constants.Padding.s)
                .background(Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.s)
                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.s).stroke(Color.spendlystDivider, lineWidth: 1))
                .overlay(alignment: .topLeading) {
                    if viewModel.note.isEmpty {
                        Text("addTransaction.note.placeholder".localized)
                            .font(.spendlystCaption)
                            .foregroundColor(.spendlystTextSecondary)
                            .padding(.horizontal, Constants.Padding.s)
                            .padding(.vertical, Constants.Padding.s)
                    }
                }
        }
    }
}

#Preview {
    AddTransactionView()
}
