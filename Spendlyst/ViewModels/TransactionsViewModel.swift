//
//  TransactionsViewModel.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import Foundation
import Combine
import SwiftData

@MainActor
class TransactionsViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet { loadTransactions() }
    }
    @Published var items: [TransactionItem] = []
    @Published var selectedCategory: String? = nil {
        didSet { loadTransactions() }
    }
    @Published var selectedPaymentMethod: String? = nil {
        didSet { loadTransactions() }
    }
    @Published var selectedTransactionKind: TransactionKind? = nil {
        didSet { loadTransactions() }
    }
    
    private var persistenceService: PersistenceService?
    private var transactions: [Transaction] = []
    
    func getTransaction(for item: TransactionItem) -> Transaction? {
        transactions.first { $0.id == item.id }
    }
    
    init(persistenceService: PersistenceService? = nil) {
        self.persistenceService = persistenceService
        if persistenceService != nil {
            loadTransactions()
        }
    }
    
    func setModelContext(_ modelContext: ModelContext) {
        if persistenceService == nil {
            persistenceService = PersistenceService(modelContext: modelContext)
            loadTransactions()
        }
    }
    
    func loadTransactions() {
        guard let persistenceService = persistenceService else { return }
        
        var fetchedTransactions = persistenceService.fetchTransactions(
            kind: selectedTransactionKind,
            category: selectedCategory,
            searchText: searchText.isEmpty ? nil : searchText
        )
        
        // Filter by payment method if selected
        if let paymentMethod = selectedPaymentMethod, !paymentMethod.isEmpty {
            fetchedTransactions = fetchedTransactions.filter { 
                ($0.paymentMethod ?? "").localizedCaseInsensitiveContains(paymentMethod) 
            }
        }
        
        // Store both Transaction and TransactionItem
        self.transactions = fetchedTransactions
        items = fetchedTransactions.map { $0.toTransactionItem() }
    }
    
    func refresh() {
        loadTransactions()
    }
    
    var groupedSections: [(title: String, items: [TransactionItem])] {
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        let filtered = items.filter { item in
            guard !searchText.isEmpty else { return true }
            return item.name.localizedCaseInsensitiveContains(searchText) ||
                   (item.category?.localizedCaseInsensitiveContains(searchText) ?? false)
        }.filter { item in
            if let kind = selectedTransactionKind {
                if item.kind != kind { return false }
            }
            if let cat = selectedCategory, !cat.isEmpty {
                if !(item.category?.localizedCaseInsensitiveContains(cat) ?? false) { return false }
            }
            if let pm = selectedPaymentMethod, !pm.isEmpty {
                if (item.paymentMethod ?? "").localizedCaseInsensitiveContains(pm) == false { return false }
            }
            return true
        }
        
        let todayItems = filtered.filter { calendar.isDate($0.date, inSameDayAs: today) }
        let yesterdayItems = filtered.filter { calendar.isDate($0.date, inSameDayAs: yesterday) }
        let earlierItems = filtered.filter { !calendar.isDate($0.date, inSameDayAs: today) && !calendar.isDate($0.date, inSameDayAs: yesterday) }
        
        var sections: [(String, [TransactionItem])] = []
        if !todayItems.isEmpty { sections.append(("transactions.section.today".localized, todayItems)) }
        if !yesterdayItems.isEmpty { sections.append(("transactions.section.yesterday".localized, yesterdayItems)) }
        if !earlierItems.isEmpty { sections.append(("transactions.section.earlier".localized, earlierItems)) }
        return sections
    }
    
    var availableCategories: [String] {
        Array(Set(items.compactMap { $0.category })).sorted()
    }
    
    var availablePaymentMethods: [String] {
        Array(Set(items.compactMap { $0.paymentMethod })).sorted()
    }
}
