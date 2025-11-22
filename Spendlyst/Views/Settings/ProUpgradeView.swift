//
//  ProUpgradeView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import SwiftUI
import StoreKit

struct ProUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storeService = StoreKitService.shared
    @State private var selectedProductID: String?
    @State private var showPurchaseSuccess = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                
                if storeService.isLoading {
                    ProgressView()
                } else {
                    ScrollView {
                        VStack(spacing: Constants.Spacing.l) {
                            headerSection
                            featuresSection
                            productsSection
                            restoreButton
                            legalSection
                        }
                        .padding(.horizontal, Constants.Padding.l)
                        .padding(.vertical, Constants.Padding.l)
                    }
                }
            }
            .navigationTitle("store.title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.spendlystTextSecondary)
                    }
                }
            }
            .alert("store.success.title".localized, isPresented: $showPurchaseSuccess) {
                Button("general.ok".localized, role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("store.success.message".localized)
            }
            .alert("general.error".localized, isPresented: .constant(storeService.errorMessage != nil)) {
                Button("general.ok".localized, role: .cancel) {
                    storeService.errorMessage = nil
                }
            } message: {
                Text(storeService.errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        VStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.spendlystPrimary, Color.spendlystSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Image(systemName: "star.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            
            Text("store.header.title".localized)
                .font(.spendlystTitle)
                .fontWeight(.bold)
                .foregroundColor(.spendlystTextPrimary)
            
            Text("store.header.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, Constants.Padding.l)
    }
    
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("store.features.title".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            
            VStack(spacing: Constants.Spacing.s) {
                ForEach(ProFeature.allCases, id: \.self) { feature in
                    FeatureRow(feature: feature)
                }
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                radius: Constants.Shadow.cardRadius,
                x: 0, y: Constants.Shadow.cardY)
    }
    
    private var productsSection: some View {
        VStack(spacing: Constants.Spacing.m) {
            if let monthlyProduct = storeService.product(for: .monthlySubscription) {
                ProductCard(
                    product: monthlyProduct,
                    isSelected: selectedProductID == monthlyProduct.id,
                    showTrialInfo: true,
                    onSelect: {
                        selectedProductID = monthlyProduct.id
                        Task {
                            if let _ = try? await storeService.purchase(monthlyProduct) {
                                showPurchaseSuccess = true
                            }
                        }
                    }
                )
            }
            
            if let annualProduct = storeService.product(for: .annualSubscription) {
                ProductCard(
                    product: annualProduct,
                    isSelected: selectedProductID == annualProduct.id,
                    showTrialInfo: true,
                    badge: "store.badge.bestValue".localized,
                    onSelect: {
                        selectedProductID = annualProduct.id
                        Task {
                            if let _ = try? await storeService.purchase(annualProduct) {
                                showPurchaseSuccess = true
                            }
                        }
                    }
                )
            }
            
            if let lifetimeProduct = storeService.product(for: .lifetimePurchase) {
                ProductCard(
                    product: lifetimeProduct,
                    isSelected: selectedProductID == lifetimeProduct.id,
                    showTrialInfo: false,
                    onSelect: {
                        selectedProductID = lifetimeProduct.id
                        Task {
                            if let _ = try? await storeService.purchase(lifetimeProduct) {
                                showPurchaseSuccess = true
                            }
                        }
                    }
                )
            }
        }
    }
    
    private var restoreButton: some View {
        Button(action: {
            Task {
                await storeService.restorePurchases()
            }
        }) {
            Text("store.restore".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystPrimary)
        }
        .padding(.vertical, Constants.Padding.s)
    }
    
    private var legalSection: some View {
        VStack(spacing: Constants.Spacing.xs) {
            Text("store.legal.info".localized)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
                .multilineTextAlignment(.center)
            
            HStack(spacing: Constants.Spacing.m) {
                Button("store.legal.terms".localized) {
                    if let url = URL(string: Constants.WebsiteURLs.terms) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.spendlystCaption)
                .foregroundColor(.spendlystPrimary)
                
                Text("•")
                    .foregroundColor(.spendlystTextSecondary)
                
                Button("store.legal.privacy".localized) {
                    if let url = URL(string: Constants.WebsiteURLs.privacy) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.spendlystCaption)
                .foregroundColor(.spendlystPrimary)
            }
        }
        .padding(.top, Constants.Padding.m)
    }
}

// MARK: - Feature Row

private struct FeatureRow: View {
    let feature: ProFeature
    
    var body: some View {
        HStack(spacing: Constants.Spacing.m) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.system(size: 20))
            
            Text(feature.displayName)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            
            Spacer()
        }
    }
}

// MARK: - Product Card

private struct ProductCard: View {
    let product: Product
    let isSelected: Bool
    let showTrialInfo: Bool
    var badge: String? = nil
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: Constants.Spacing.m) {
                HStack {
                    VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                        Text(product.displayName)
                            .font(.spendlystHeadline)
                            .foregroundColor(.spendlystTextPrimary)
                        
                        if showTrialInfo {
                            Text("store.trial.info".localized)
                                .font(.spendlystCaption)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Spacer()
                    
                    if let badge = badge {
                        Text(badge)
                            .font(.spendlystCaption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, Constants.Padding.s)
                            .padding(.vertical, 4)
                            .background(Color.green)
                            .cornerRadius(Constants.CornerRadius.s)
                    }
                }
                
                Text(product.description)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    Text(product.displayPrice)
                        .font(.spendlystTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.spendlystPrimary)
                    
                    if showTrialInfo {
                        Text("store.trial.period".localized)
                            .font(.spendlystCaption)
                            .foregroundColor(.spendlystTextSecondary)
                    }
                    
                    Spacer()
                }
            }
            .padding()
            .background(
                isSelected
                    ? Color.spendlystPrimary.opacity(0.1)
                    : Color.spendlystCardBackground
            )
            .cornerRadius(Constants.CornerRadius.l)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.l)
                    .stroke(isSelected ? Color.spendlystPrimary : Color.spendlystDivider, lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                    radius: Constants.Shadow.cardRadius,
                    x: 0, y: Constants.Shadow.cardY)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ProUpgradeView()
}


