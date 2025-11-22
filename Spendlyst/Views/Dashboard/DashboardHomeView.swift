//
//  DashboardHomeView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI
import WidgetKit

struct DashboardHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = DashboardHomeViewModel()
    @StateObject private var budgetsViewModel = BudgetsViewModel()
    @State private var showBudgets: Bool = false
    @State private var showAddTransaction: Bool = false
    @Binding var selectedTab: MainTab
    
    @State private var subscriptionCandidates: [SubscriptionCandidate] = []
    @State private var showSubscriptions = false
    @State private var insights: [SpendingInsight] = []
    
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            
            if viewModel.transactions.isEmpty {
                // Show empty state
                EmptyStateView(
                    icon: "tray.fill",
                    title: "emptyState.dashboard.title".localized,
                    message: "emptyState.dashboard.message".localized,
                    actionTitle: "emptyState.dashboard.action".localized,
                    action: { showAddTransaction = true }
                )
            } else {
                ScrollView {
                    VStack(spacing: Constants.Spacing.l) {
                        headerView
                        
                        // Subscription Alert
                        if !subscriptionCandidates.isEmpty {
                            subscriptionAlertCard
                        }
                        
                        balanceCard
                        summaryCards
                        budgetStatusCard
                        if !insights.isEmpty {
                            insightsCard
                        }
                        transactionsSection
                    }
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.l)
                }
            }
        }
        .sheet(isPresented: $showBudgets) {
            BudgetsView()
        }
        .sheet(isPresented: $showSubscriptions) {
            SubscriptionsView(candidates: subscriptionCandidates, onConfirm: { candidate in
                confirmSubscription(candidate)
            }, onIgnore: { candidate in
                ignoreSubscription(candidate)
            })
        }
        .sheet(isPresented: $showAddTransaction) {
            AddTransactionView()
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
            budgetsViewModel.setModelContext(modelContext)
            checkForSubscriptions()
            loadInsights()
        }
        .onReceive(NotificationCenter.default.publisher(for: .transactionsDidChange)) { _ in
            // Refresh dashboard data when transactions change
            viewModel.loadData()
            budgetsViewModel.loadData()
            checkForSubscriptions()
            loadInsights()
            // Reload widget timeline
            WidgetCenter.shared.reloadTimelines(ofKind: "SpendlystWidget")
        }
        .onReceive(NotificationCenter.default.publisher(for: .budgetsDidChange)) { _ in
            // Refresh budgets when they change
            budgetsViewModel.loadData()
            loadInsights()
        }
    }
    
    private func checkForSubscriptions() {
        // This runs on main thread but the service logic is light enough for now
        // Ideally move to background task
        Task {
            let candidates = SubscriptionService.shared.detectSubscriptions(from: viewModel.transactions.map { Transaction(from: $0) }) // Converting items back to model briefly or fetch full models
            // Note: The viewModel currently has TransactionItems which are lightweight structs.
            // Ideally we should fetch full transactions or update detectSubscriptions to work with Items.
            // For simplicity here, let's assume we can use the PersistenceService to get full objects or just use the items if we updated TransactionItem.
            // Since I updated Transaction model but not Item, let's fetch fresh.
            
            if let persistenceService = viewModel.persistenceService {
                let allTransactions = persistenceService.fetchTransactions() // Fetch all for analysis
                let detected = SubscriptionService.shared.detectSubscriptions(from: allTransactions)
                await MainActor.run {
                    self.subscriptionCandidates = detected
                }
            }
        }
    }
    
    private func confirmSubscription(_ candidate: SubscriptionCandidate) {
        // Mark transactions as recurring
        guard let persistenceService = viewModel.persistenceService else { return }
        
        for tx in candidate.relatedTransactions {
            tx.isRecurring = true
            try? persistenceService.updateTransaction(tx)
        }
        
        // Refresh list
        checkForSubscriptions()
        showSubscriptions = false
    }
    
    private func ignoreSubscription(_ candidate: SubscriptionCandidate) {
        // Could mark as ignored in a separate preferences store
        // For now just remove from local list
        subscriptionCandidates.removeAll { $0.id == candidate.id }
        if subscriptionCandidates.isEmpty {
            showSubscriptions = false
        }
    }
    
    // MARK: - Sections
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            // Hide user name since there's no login yet
            // Text(String(format: "dashboard.greeting".localized, viewModel.userName))
            Text("dashboard.greeting.guest".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("dashboard.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private var subscriptionAlertCard: some View {
        Button(action: { showSubscriptions = true }) {
            HStack(spacing: Constants.Spacing.m) {
                ZStack {
                    Circle()
                        .fill(Color.spendlystPrimary.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: "sparkles")
                        .foregroundColor(.spendlystPrimary)
                        .font(.system(size: 24))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("dashboard.subscriptions.title".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    Text(String(format: "dashboard.subscriptions.subtitle".localized, subscriptionCandidates.count))
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.spendlystIconGray)
            }
            .padding()
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.l)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.l)
                    .stroke(Color.spendlystPrimary.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: .spendlystPrimary.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
    
    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("dashboard.card.currentBalance.title".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextSecondary)
            
            Text(viewModel.formattedBalance)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            
            HStack(spacing: Constants.Spacing.s) {
                Image(systemName: viewModel.balanceDeltaPct >= 0 ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: Constants.IconSize.s, weight: .semibold))
                    .foregroundColor(viewModel.balanceDeltaPct >= 0 ? .green : .red)
                Text(viewModel.deltaText)
                    .font(.spendlystBody)
                    .foregroundColor(viewModel.balanceDeltaPct >= 0 ? .green : .red)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                radius: Constants.Shadow.cardRadius,
                x: 0, y: Constants.Shadow.cardY)
    }
    
    private var summaryCards: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Constants.Spacing.m) {
                SummaryCard(icon: "rectangle.grid.1x2.fill",
                            title: "dashboard.summary.thisWeek.title".localized,
                            subtitle: "\(viewModel.thisWeekSpent.formatted()) Spent")
                SummaryCard(icon: "calendar",
                            title: "dashboard.summary.thisMonth.title".localized,
                            subtitle: "\(viewModel.thisMonthSpent.formatted()) Spent")
            }
            .padding(.horizontal, Constants.Padding.xs)
        }
    }
    
    private var budgetStatusCard: some View {
        BudgetStatusCard(
            budgetsViewModel: budgetsViewModel,
            action: { showBudgets = true }
        )
    }
    
    private var insightsCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.spendlystAccent)
                Text("insights.title".localized)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
            }
            
            VStack(alignment: .leading, spacing: Constants.Spacing.s) {
                ForEach(insights.prefix(2)) { insight in
                    HStack(alignment: .top, spacing: Constants.Spacing.s) {
                        Circle()
                            .fill(insightColor(for: insight.type))
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(insight.title)
                                .font(.spendlystSubheadline)
                                .foregroundColor(.spendlystTextPrimary)
                            Text(insight.description)
                                .font(.spendlystCaption)
                                .foregroundColor(.spendlystTextSecondary)
                                .lineLimit(2)
                        }
                    }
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
    
    private func loadInsights() {
        guard let persistenceService = viewModel.persistenceService else { return }
        let transactions = persistenceService.fetchTransactions()
        let budgets = persistenceService.fetchBudgets()
        insights = InsightsService.shared.generateInsights(
            transactions: transactions,
            budgets: budgets,
            persistenceService: persistenceService
        )
    }
    
    private func insightColor(for type: SpendingInsight.InsightType) -> Color {
        switch type {
        case .budgetAlert: return .spendlystCategoryCoral
        case .spendingTrend: return .spendlystPrimary
        case .unusualPattern: return .spendlystCategoryYellow
        case .categoryAnalysis: return .spendlystAccent
        case .savingsOpportunity: return .green
        }
    }
    
    private var transactionsSection: some View {
        VStack(spacing: Constants.Spacing.m) {
            HStack {
                Text("dashboard.transactions.title".localized)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                Spacer()
                Button("dashboard.transactions.seeAll".localized) {
                    selectedTab = .transactions
                }
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystPrimary)
            }
            ForEach(viewModel.transactions) { tx in
                TransactionRow(item: tx)
            }
        }
    }
}

// MARK: - Components

private struct SummaryCard: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            ZStack {
                Circle()
                    .fill(Color.spendlystPrimary.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .foregroundColor(.spendlystPrimary)
            }
            Text(title)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            Text(subtitle)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
        }
        .padding()
        .frame(width: 220, alignment: .leading)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                .stroke(Color.spendlystDivider, lineWidth: 1)
        )
    }
}

private struct BudgetStatusCard: View {
    let budgetsViewModel: BudgetsViewModel
    let action: () -> Void
    
    private var statusSummary: String {
        let groups = budgetsViewModel.groupedBudgets
        let onTrack = groups.first(where: { $0.status == .onTrack })?.budgets.count ?? 0
        let approaching = groups.first(where: { $0.status == .approachingLimit })?.budgets.count ?? 0
        let exceeded = groups.first(where: { $0.status == .exceeded })?.budgets.count ?? 0
        
        var parts: [String] = []
        if onTrack > 0 {
            parts.append("\(onTrack) " + "budgets.status.onTrack".localized)
        }
        if approaching > 0 {
            parts.append("\(approaching) " + "budgets.status.approaching".localized)
        }
        if exceeded > 0 {
            parts.append("\(exceeded) " + "budgets.status.exceeded".localized)
        }
        
        if parts.isEmpty {
            return "dashboard.summary.budget.noBudgets".localized
        }
        
        return parts.joined(separator: ", ")
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Constants.Spacing.m) {
                ZStack {
                    Circle()
                        .fill(Color.spendlystPrimary.opacity(0.12))
                        .frame(width: 48, height: 48)
                    Image("budgetIcon")
                        .resizable()
                        .frame(width: 48, height: 48)
                        .font(.system(size: Constants.IconSize.m, weight: .medium))
                        .foregroundColor(.spendlystPrimary)
                }
                
                VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                    Text("dashboard.summary.budget.title".localized)
                        .font(.spendlystSubheadline)
                        .foregroundColor(.spendlystTextPrimary)
                    Text(statusSummary)
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystTextSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: Constants.IconSize.s, weight: .semibold))
                    .foregroundColor(.spendlystIconGray)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.m)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                    .stroke(Color.spendlystDivider, lineWidth: 1)
            )
            .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                    radius: Constants.Shadow.cardRadius,
                    x: 0, y: Constants.Shadow.cardY)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private struct TransactionRow: View {
    let item: TransactionItem
    
    var amountText: String {
        // For expenses, the amount might already be negative, so use absolute value
        // For income, show with + prefix
        if item.kind == .income {
            return "+\(item.amount.formatted())"
        } else {
            // Use absolute value to avoid double negative
            let absAmount = Money(abs(item.amount.amount), currencyCode: item.amount.currencyCode)
            return "-\(absAmount.formatted())"
        }
    }
    
    var amountColor: Color {
        item.kind == .income ? .green : .red
    }
    
    var body: some View {
        HStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle()
                    .fill((item.kind == .income ? Color.green : Color.red).opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: item.kind == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .foregroundColor(item.kind == .income ? .green : .red)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystTextPrimary)
                Text(item.date, style: .date)
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
            Spacer()
            Text(amountText)
                .font(.spendlystSubheadline)
                .foregroundColor(amountColor)
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                .stroke(Color.spendlystDivider, lineWidth: 1)
        )
    }
}

private extension String {
    func prepending(_ prefix: String) -> String { prefix + self }
}

#Preview {
    DashboardHomeView(selectedTab: .constant(.dashboard))
}
