//
//  StoreKitService.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import Foundation
import StoreKit
import Combine

// MARK: - Product Identifiers

enum ProductIdentifier: String, CaseIterable {
    case monthlySubscription = "com.spendlyst.pro.monthly"
    case annualSubscription = "com.spendlyst.pro.annual"
    case lifetimePurchase = "com.spendlyst.pro.lifetime"
    
    var displayName: String {
        switch self {
        case .monthlySubscription:
            return "store.product.monthly.title".localized
        case .annualSubscription:
            return "store.product.annual.title".localized
        case .lifetimePurchase:
            return "store.product.lifetime.title".localized
        }
    }
    
    var description: String {
        switch self {
        case .monthlySubscription:
            return "store.product.monthly.description".localized
        case .annualSubscription:
            return "store.product.annual.description".localized
        case .lifetimePurchase:
            return "store.product.lifetime.description".localized
        }
    }
}

// MARK: - Pro Features

enum ProFeature: String, CaseIterable {
    case unlimitedOCRScans
    case advancedAnalytics
    case csvExport
    case pdfExport
    case customCategories
    case unlimitedBudgets
    case prioritySupport
    
    var displayName: String {
        switch self {
        case .unlimitedOCRScans:
            return "store.feature.unlimitedScans".localized
        case .advancedAnalytics:
            return "store.feature.advancedAnalytics".localized
        case .csvExport:
            return "store.feature.csvExport".localized
        case .pdfExport:
            return "store.feature.pdfExport".localized
        case .customCategories:
            return "store.feature.customCategories".localized
        case .unlimitedBudgets:
            return "store.feature.unlimitedBudgets".localized
        case .prioritySupport:
            return "store.feature.prioritySupport".localized
        }
    }
}

// MARK: - Store Kit Service

@MainActor
class StoreKitService: ObservableObject {
    static let shared = StoreKitService()
    
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProductIDs: Set<String> = []
    @Published var isProUser: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private var updateListenerTask: Task<Void, Never>?
    private let productIDs = ProductIdentifier.allCases.map { $0.rawValue }
    
    // Free tier limits
    private let freeOCRScansPerMonth = 10
    @Published var ocrScansUsedThisMonth: Int = 0 {
        didSet {
            UserDefaults.standard.set(ocrScansUsedThisMonth, forKey: "ocrScansUsedThisMonth")
        }
    }
    
    private init() {
        // Load OCR count from UserDefaults
        self.ocrScansUsedThisMonth = UserDefaults.standard.integer(forKey: "ocrScansUsedThisMonth")
        
        // Start listening for transactions
        updateListenerTask = listenForTransactions()
        
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
        
        // Check if a new month has started to reset OCR count
        resetOCRCountIfNeeded()
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Product Loading
    
    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let storeProducts = try await Product.products(for: productIDs)
            self.products = storeProducts.sorted { product1, product2 in
                // Sort: monthly, annual, lifetime
                let order1 = productOrder(product1.id)
                let order2 = productOrder(product2.id)
                return order1 < order2
            }
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
            print("StoreKit error loading products: \(error)")
        }
    }
    
    private func productOrder(_ productID: String) -> Int {
        switch productID {
        case ProductIdentifier.monthlySubscription.rawValue: return 1
        case ProductIdentifier.annualSubscription.rawValue: return 2
        case ProductIdentifier.lifetimePurchase.rawValue: return 3
        default: return 999
        }
    }
    
    // MARK: - Purchase Handling
    
    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        // Start the purchase
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            // Check if the transaction is verified
            let transaction = try checkVerified(verification)
            
            // Update purchased products
            await updatePurchasedProducts()
            
            // Finish the transaction
            await transaction.finish()
            
            return transaction
            
        case .userCancelled:
            return nil
            
        case .pending:
            errorMessage = "store.error.pending".localized
            return nil
            
        @unknown default:
            errorMessage = "store.error.unknown".localized
            return nil
        }
    }
    
    // MARK: - Restore Purchases
    
    func restorePurchases() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            errorMessage = "Failed to restore purchases: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Transaction Verification
    
    nonisolated private func checkVerified<T>(_ result: StoreKit.VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }
    
    // MARK: - Update Purchased Products
    
    func updatePurchasedProducts() async {
        var purchasedIDs: Set<String> = []
        
        for await result in StoreKit.Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                purchasedIDs.insert(transaction.productID)
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }
        
        self.purchasedProductIDs = purchasedIDs
        self.isProUser = !purchasedIDs.isEmpty
    }
    
    // MARK: - Transaction Listener
    
    private func listenForTransactions() -> Task<Void, Never> {
        return Task.detached { [weak self] in
            guard let self = self else { return }
            
            for await result in StoreKit.Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }
    
    // MARK: - Feature Access Control
    
    func canUseOCRScan() -> Bool {
        if isProUser {
            return true
        }
        return ocrScansUsedThisMonth < freeOCRScansPerMonth
    }
    
    func incrementOCRScan() {
        if !isProUser {
            ocrScansUsedThisMonth += 1
        }
    }
    
    func remainingOCRScans() -> Int {
        if isProUser {
            return Int.max // Unlimited
        }
        return max(0, freeOCRScansPerMonth - ocrScansUsedThisMonth)
    }
    
    func canExportData() -> Bool {
        return isProUser
    }
    
    func canUseAdvancedAnalytics() -> Bool {
        return isProUser
    }
    
    func canCreateCustomCategories() -> Bool {
        return isProUser
    }
    
    func canStoreReceipts() -> Bool {
        return isProUser
    }
    
    func canCreateUnlimitedBudgets() -> Bool {
        return isProUser
    }
    
    // MARK: - Monthly Reset
    
    private func resetOCRCountIfNeeded() {
        let lastResetKey = "lastOCRResetDate"
        let calendar = Calendar.current
        let now = Date()
        
        if let lastReset = UserDefaults.standard.object(forKey: lastResetKey) as? Date {
            // Check if we're in a new month
            let lastMonth = calendar.component(.month, from: lastReset)
            let currentMonth = calendar.component(.month, from: now)
            let lastYear = calendar.component(.year, from: lastReset)
            let currentYear = calendar.component(.year, from: now)
            
            if currentYear > lastYear || (currentYear == lastYear && currentMonth > lastMonth) {
                // Reset the count
                ocrScansUsedThisMonth = 0
                UserDefaults.standard.set(now, forKey: lastResetKey)
            }
        } else {
            // First time, set the date
            UserDefaults.standard.set(now, forKey: lastResetKey)
        }
    }
    
    // MARK: - Product Helpers
    
    func product(for identifier: ProductIdentifier) -> Product? {
        return products.first { $0.id == identifier.rawValue }
    }
    
    func displayPrice(for product: Product) -> String {
        return product.displayPrice
    }
    
    func hasPurchased(_ identifier: ProductIdentifier) -> Bool {
        return purchasedProductIDs.contains(identifier.rawValue)
    }
}

// MARK: - Store Error

enum StoreError: Error, LocalizedError {
    case verificationFailed
    case purchaseFailed
    case restoreFailed
    
    var errorDescription: String? {
        switch self {
        case .verificationFailed:
            return "store.error.verificationFailed".localized
        case .purchaseFailed:
            return "store.error.purchaseFailed".localized
        case .restoreFailed:
            return "store.error.restoreFailed".localized
        }
    }
}
