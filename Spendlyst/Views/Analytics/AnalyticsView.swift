//
//  AnalyticsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AnalyticsViewModel()
    @StateObject private var storeService = StoreKitService.shared
    @State private var showTrendInfo = false
    @State private var showProUpgrade = false
    @State private var insights: [SpendingInsight] = []
    @Binding var selectedTab: MainTab
    
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            
            if viewModel.chartData.isEmpty {
                // Show empty state when no data
                EmptyStateView(
                    icon: "chart.bar.fill",
                    title: "emptyState.analytics.title".localized,
                    message: "emptyState.analytics.message".localized,
                    actionTitle: "emptyState.analytics.action".localized,
                    action: { selectedTab = .dashboard }
                )
            } else {
                ScrollView {
                    VStack(spacing: Constants.Spacing.l) {
                        header
                        rangeChips
                        summaryCards
                        if storeService.canUseAdvancedAnalytics() {
                            heatmapCard // Added Heatmap - Pro feature
                            tipsCard // Pro feature
                        } else {
                            proUpgradeCard
                        }
                        trendCard
                        breakdownCard
                    }
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.l)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.setModelContext(modelContext)
            loadInsights()
        }
        .onReceive(NotificationCenter.default.publisher(for: .transactionsDidChange)) { _ in
            // Refresh analytics data when transactions change
            viewModel.loadData()
            loadInsights()
        }
        .onReceive(NotificationCenter.default.publisher(for: .budgetsDidChange)) { _ in
            loadInsights()
        }
        .alert("About Spending Trend", isPresented: $showTrendInfo) {
            Button("general.ok".localized, role: .cancel) { }
        } message: {
            Text("This chart visualizes your spending pattern over time.\n\nThe large number shows your spending for the most recent period (e.g., today, this week, or this month) within your selected range.\n\nThe line helps you spot spikes or drops in your expenses.")
        }
        .sheet(isPresented: $showProUpgrade) {
            ProUpgradeView()
        }
    }
    
    private var proUpgradeCard: some View {
        Button(action: { showProUpgrade = true }) {
            VStack(spacing: Constants.Spacing.m) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.spendlystPrimary)
                
                Text("analytics.pro.title".localized)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                    .multilineTextAlignment(.center)
                
                Text("analytics.pro.message".localized)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                    .multilineTextAlignment(.center)
                
                Text("analytics.pro.upgrade".localized)
                    .font(.spendlystSubheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, Constants.Padding.l)
                    .padding(.vertical, Constants.Padding.s)
                    .background(Color.spendlystPrimary)
                    .cornerRadius(Constants.CornerRadius.m)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.l)
            .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var header: some View {
        HStack {
            Text("analytics.title".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            Spacer()
        }
    }
    
    private var rangeChips: some View {
        HStack(spacing: Constants.Spacing.s) {
            chip(text: "analytics.range.thisWeek".localized, selected: viewModel.range == .week) { viewModel.range = .week }
            chip(text: "analytics.range.thisMonth".localized, selected: viewModel.range == .month) { viewModel.range = .month }
            chip(text: "analytics.range.thisYear".localized, selected: viewModel.range == .year) { viewModel.range = .year }
            Spacer()
        }
    }
    
    private func chip(text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.spendlystCaption)
                .foregroundColor(selected ? .white : .spendlystTextPrimary)
                .padding(.horizontal, Constants.Padding.m)
                .padding(.vertical, Constants.Padding.s)
                .background(selected ? Color.spendlystPrimary : Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.l)
                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.l).stroke(Color.spendlystDivider, lineWidth: selected ? 0 : 1))
        }
    }
    
    private var summaryCards: some View {
        HStack(spacing: Constants.Spacing.m) {
            summaryCard(title: "analytics.totalSpent".localized, value: viewModel.totalSpent.formatted(), color: .red)
            summaryCard(title: "analytics.totalIncome".localized, value: viewModel.totalIncome.formatted(), color: .green)
        }
    }
    
    private func summaryCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text(title)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(value)
                .font(.spendlystHeadline)
                .foregroundColor(color)
                .lineLimit(1)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var heatmapCard: some View {
        HeatmapCalendarView(data: viewModel.dailySpending)
    }
    
    private var trendCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            HStack {
                Text("analytics.spendingTrend".localized)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                
                Spacer()
                
                Button(action: { showTrendInfo = true }) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: Constants.IconSize.s))
                        .foregroundColor(.spendlystTextSecondary)
                }
            }
            
            let data = viewModel.chartData
            let currentVal = data.last?.value ?? 0
            
            VStack(alignment: .leading, spacing: 0) {
                // Display current value as positive
                Text(Money(currentVal).formatted())
                    .font(.spendlystTitle)
                    .foregroundColor(.spendlystTextPrimary)
                Text("analytics.trend.current".localized)
                    .font(.spendlystCaption)
                    .foregroundColor(.spendlystTextSecondary)
            }
            .padding(.bottom, Constants.Padding.s)
            
            Chart(data) { point in
                LineMark(
                    x: .value("Date", point.label),
                    y: .value("Amount", point.value)
                )
                .foregroundStyle(Color.red)
                // Use monotone for smoother curves without overshooting
                .interpolationMethod(.monotone)
                // Removed symbols for cleaner look
                
                AreaMark(
                    x: .value("Date", point.label),
                    y: .value("Amount", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.red.opacity(0.2), Color.red.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.monotone)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel() {
                        if let doubleValue = value.as(Double.self) {
                            // Ensure no negative labels just in case
                            Text("\(Int(abs(doubleValue)))")
                                .font(.caption2)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(position: .bottom) { _ in
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            // Ensure chart starts at 0
            .chartYScale(domain: .automatic(includesZero: true))
            .frame(height: 200)
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("analytics.categoryBreakdown".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            HStack {
                // Donut using real proportions
                ZStack {
                    Circle().stroke(Color.spendlystDivider, lineWidth: 12).frame(width: 160, height: 160)
                    let data = viewModel.categoryBreakdown
                    let total = max(data.map { $0.value }.reduce(0, +), 1) // Avoid divide by zero
                    
                    ForEach(Array(data.enumerated()), id: \.offset) { idx, item in
                        let startFrac = data.prefix(idx).map { $0.value }.reduce(0, +) / total
                        let endFrac = startFrac + (item.value / total)
                        
                        // Ensure fractions are valid (0-1)
                        if total > 0 && item.value > 0 {
                            Circle()
                                .trim(from: CGFloat(startFrac), to: CGFloat(endFrac))
                                .stroke(colorForIndex(idx), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .frame(width: 160, height: 160)
                                .rotationEffect(.degrees(-90))
                        }
                    }
                    VStack {
                        Text("analytics.chart.total".localized).font(.spendlystCaption).foregroundColor(.spendlystTextSecondary)
                        Text(viewModel.totalSpent.formatted()).font(.spendlystHeadline)
                    }
                }
                Spacer()
                VStack(alignment: .leading, spacing: Constants.Spacing.s) {
                    ForEach(Array(viewModel.categoryBreakdown.enumerated()), id: \.offset) { idx, item in
                        HStack(spacing: Constants.Spacing.s) {
                            Circle().fill(colorForIndex(idx)).frame(width: 10, height: 10)
                            Text("\(item.name) (\(Int(item.value)))").font(.spendlystCaption).foregroundColor(.spendlystTextSecondary)
                        }
                    }
                }
                Spacer()
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.spendlystAccent)
                Text("analytics.tips.title".localized)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
            }
            
            if insights.isEmpty {
                Text("insights.empty.message".localized)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
            } else {
                VStack(alignment: .leading, spacing: Constants.Spacing.s) {
                    ForEach(insights.prefix(3)) { insight in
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
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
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
    
    private func colorForIndex(_ index: Int) -> Color {
        let palette: [Color] = [.red, .teal, .purple, .yellow, .orange, .mint]
        return palette[index % palette.count]
    }
}

#Preview {
    AnalyticsView(selectedTab: .constant(.dashboard))
}
