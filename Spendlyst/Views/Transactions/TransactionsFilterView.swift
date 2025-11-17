//
//  TransactionsFilterView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct TransactionsFilterView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCategory: String?
    @Binding var selectedPaymentMethod: String?
    @Binding var selectedTransactionKind: TransactionKind?
    
    let categories: [String]
    let paymentMethods: [String]
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("transactions.filter.type".localized)) {
                    filterRow(title: "transactions.nofilter".localized, value: nil, isSelected: selectedTransactionKind == nil) {
                        selectedTransactionKind = nil
                    }
                    filterRow(title: "transactions.filter.expense".localized, value: nil, isSelected: selectedTransactionKind == .expense) {
                        selectedTransactionKind = .expense
                    }
                    filterRow(title: "transactions.filter.income".localized, value: nil, isSelected: selectedTransactionKind == .income) {
                        selectedTransactionKind = .income
                    }
                }
                if !categories.isEmpty {
                    Section(header: Text("txDetails.category".localized)) {
                        filterRow(title: "transactions.nofilter".localized, value: nil, isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(categories, id: \.self) { cat in
                            filterRow(title: cat, value: cat, isSelected: selectedCategory == cat) {
                                selectedCategory = cat
                            }
                        }
                    }
                }
                if !paymentMethods.isEmpty {
                    Section(header: Text("txDetails.paymentMethod".localized)) {
                        filterRow(title: "transactions.nofilter".localized, value: nil, isSelected: selectedPaymentMethod == nil) {
                            selectedPaymentMethod = nil
                        }
                        ForEach(paymentMethods, id: \.self) { pm in
                            filterRow(title: pm, value: pm, isSelected: selectedPaymentMethod == pm) {
                                selectedPaymentMethod = pm
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("transactions.filter".localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("addTransaction.save.nav".localized) { dismiss() }
                }
            }
        }
    }
    
    private func filterRow(title: String, value: String?, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).foregroundColor(.spendlystTextPrimary)
                Spacer()
                if isSelected { Image(systemName: "checkmark").foregroundColor(.spendlystPrimary) }
            }
        }
    }
}

#Preview {
    TransactionsFilterView(selectedCategory: .constant(nil), selectedPaymentMethod: .constant(nil), selectedTransactionKind: .constant(nil), categories: ["Food","Shopping"], paymentMethods: ["Card","Apple Pay"])
}


