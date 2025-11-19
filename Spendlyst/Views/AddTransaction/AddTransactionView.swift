//
//  AddTransactionView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let editingTransaction: Transaction?
    @StateObject private var viewModel: AddTransactionViewModel
    // Using Apple's default compact pickers inline (no sheets)
    @FocusState private var isAmountFocused: Bool
    
    init(editingTransaction: Transaction? = nil) {
        self.editingTransaction = editingTransaction
        _viewModel = StateObject(wrappedValue: AddTransactionViewModel(editingTransaction: editingTransaction))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: Constants.Spacing.m) {
                        typeToggle
                        amountInput
                        paymentMethodView
                        categoryGrid
                        dateTimeInputs
                        noteInput
                    }
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.m)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    isAmountFocused = false
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
            .navigationTitle(viewModel.isEditing ? "txDetails.edit".localized : "addTransaction.title".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("addTransaction.save.nav".localized) {
                        if viewModel.save() { dismiss() }
                    }
                    .disabled(!viewModel.isFormValid)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isAmountFocused = false
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
        .onAppear {
            // Set the modelContext from environment
            viewModel.setModelContext(modelContext)
        }
        .onReceive(NotificationCenter.default.publisher(for: .categoriesDidChange)) { _ in
            // Refresh categories when they change
            viewModel.refreshCategories()
        }
        }
    }
    
    private var paymentMethodView: some View {
        Group {
            if viewModel.isExpense {
                VStack(alignment: .leading, spacing: Constants.Spacing.s) {
                    Text("addTransaction.paymentMethod".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Constants.Spacing.m) {
                            paymentChip(title: "addTransaction.paymentMethod.cash".localized, value: "Cash")
                            paymentChip(title: "addTransaction.paymentMethod.card".localized, value: "Card")
                            paymentChip(title: "addTransaction.paymentMethod.applePay".localized, value: "Apple Pay")
                            paymentChip(title: "addTransaction.paymentMethod.bank".localized, value: "Bank Transfer")
                        }
                        .padding(.vertical, Constants.Padding.xs)
                    }
                }
            }
        }
    }

    private func paymentChip(title: String, value: String) -> some View {
        Button(action: { viewModel.paymentMethod = value }) {
            Text(title)
                .font(.spendlystBody)
                .foregroundColor(viewModel.paymentMethod == value ? .white : .spendlystTextPrimary)
                .padding(.horizontal, Constants.Padding.m)
                .padding(.vertical, Constants.Padding.s)
                .background(viewModel.paymentMethod == value ? Color.spendlystPrimary : Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.m)
                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.m).stroke(Color.spendlystDivider, lineWidth: 1))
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
                .focused($isAmountFocused)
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
                    ForEach(viewModel.availableCategories) { category in
                        categoryCard(category: category)
                    }
                }
                .padding(.vertical, Constants.Padding.xs)
            }
        }
    }
    
    private func categoryCard(category: Category) -> some View {
        Button(action: { viewModel.selectedCategory = category }) {
            VStack(spacing: Constants.Spacing.xs) {
                ZStack {
                    Circle()
                        .fill(viewModel.selectedCategory?.id == category.id ?
                              category.colorToken.color.opacity(0.2) :
                              Color.spendlystDivider.opacity(0.3))
                        .frame(width: 40, height: 40)
                    Image(systemName: category.iconSystemName.isEmpty ? "dollarsign" : category.iconSystemName)
                        .font(.system(size: Constants.IconSize.m, weight: .semibold))
                        .foregroundColor(viewModel.selectedCategory?.id == category.id ?
                                       category.colorToken.color :
                                       .spendlystIconGray)
                }
                Text(category.name)
                    .font(.spendlystCaption)
                    .foregroundColor(viewModel.selectedCategory?.id == category.id ?
                                   .spendlystTextPrimary :
                                   .spendlystTextSecondary)
            }
            .padding(.horizontal, Constants.Padding.m)
            .padding(.vertical, Constants.Padding.s)
            .background(viewModel.selectedCategory?.id == category.id ?
                       category.colorToken.color.opacity(0.1) :
                       Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.m)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                    .stroke(viewModel.selectedCategory?.id == category.id ?
                           category.colorToken.color :
                           Color.spendlystDivider, lineWidth: viewModel.selectedCategory?.id == category.id ? 2 : 1)
            )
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
