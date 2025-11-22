//
//  SpendlystWidget.swift
//  SpendlystWidget
//
//  Created by Gider, Cagri on 21.11.2025.
//

import WidgetKit
import SwiftUI
import SwiftData

// MARK: - Widget Entry

struct BudgetInfo: Identifiable {
    let id: UUID
    let categoryName: String
    let spent: Decimal
    let budget: Decimal
    let status: BudgetStatus
}

struct BalanceEntry: TimelineEntry {
    let date: Date
    let balance: Decimal
    let todaySpent: Decimal
    let currencySymbol: String
    let budgets: [BudgetInfo]
}

// MARK: - Timeline Provider

struct BalanceProvider: TimelineProvider {
    func placeholder(in context: Context) -> BalanceEntry {
        BalanceEntry(
            date: Date(),
            balance: 1234.56,
            todaySpent: 45.00,
            currencySymbol: Locale.current.currencySymbol ?? "$",
            budgets: [
                BudgetInfo(id: UUID(), categoryName: "Groceries", spent: 250, budget: 500, status: .onTrack),
                BudgetInfo(id: UUID(), categoryName: "Dining", spent: 450, budget: 400, status: .exceeded)
            ]
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (BalanceEntry) -> Void) {
        // For snapshot (widget gallery), try to fetch real data
        Task {
            let (balance, todaySpent, budgets) = await fetchBalanceData()
        let entry = BalanceEntry(
            date: Date(),
                balance: balance,
                todaySpent: todaySpent,
                currencySymbol: Locale.current.currencySymbol ?? "$",
                budgets: budgets
        )
        completion(entry)
        }
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<BalanceEntry>) -> Void) {
        Task {
            let (balance, todaySpent, budgets) = await fetchBalanceData()
            
            let entry = BalanceEntry(
                date: Date(),
                balance: balance,
                todaySpent: todaySpent,
                currencySymbol: Locale.current.currencySymbol ?? "$",
                budgets: budgets
            )
            
            // Update every 15 minutes
            let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            
            completion(timeline)
        }
    }
    
    private func fetchBalanceData() async -> (Decimal, Decimal, [BudgetInfo]) {
        // Access SwiftData to fetch balance and today's spending
        do {
            let schema = Schema([
                Transaction.self,
                CategoryData.self,
                BudgetData.self,
            ])
            
            // Try to use App Group to share database with main app
            let appGroupIdentifier = "group.cagri.gider.business.Spendlyst"
            var modelConfiguration: ModelConfiguration
            
            if let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
                // Use shared App Group container
                let databaseURL = containerURL.appendingPathComponent("default.store")
                modelConfiguration = ModelConfiguration(schema: schema, url: databaseURL)
            } else {
                // Fallback: Try to find the default database location
                // This matches where the main app stores its data
                let appSupportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                let defaultStoreURL = appSupportURL.appendingPathComponent("default.store")
                modelConfiguration = ModelConfiguration(schema: schema, url: defaultStoreURL)
            }
            
            let modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
            let context = ModelContext(modelContainer)
            
            // Fetch all transactions
            let descriptor = FetchDescriptor<Transaction>(
                sortBy: [SortDescriptor(\Transaction.date, order: .reverse)]
            )
            let transactions = try context.fetch(descriptor)
            
            // If no transactions found, return zeros
            if transactions.isEmpty {
                print("Widget: No transactions found in database")
                return (0, 0, [])
            }
            
            // Calculate balance (sum of all transactions)
            let balance = transactions.reduce(Decimal(0)) { $0 + $1.amount }
            
            // Calculate today's spending
            let calendar = Calendar.current
            let todayTransactions = transactions.filter { calendar.isDate($0.date, inSameDayAs: Date()) }
            let todaySpent = todayTransactions
                .filter { $0.transactionKind == .expense }
                .reduce(Decimal(0)) { total, transaction in
                    total + abs(transaction.amount)
                }
            
            // Fetch budgets
            let budgetDescriptor = FetchDescriptor<BudgetData>()
            let budgetData = try context.fetch(budgetDescriptor)
            
            // Calculate budget info
            var budgetInfos: [BudgetInfo] = []
            for budget in budgetData {
                let spent = calculateSpentAmount(for: budget, transactions: transactions, calendar: calendar)
                let budgetAmount = budget.amount // Already a Decimal
                let status = calculateBudgetStatus(spent: spent, budget: budgetAmount)
                
                budgetInfos.append(BudgetInfo(
                    id: budget.id,
                    categoryName: budget.categoryName,
                    spent: spent,
                    budget: budgetAmount,
                    status: status
                ))
            }
            
            // Sort budgets: exceeded first, then approaching limit, then on track
            budgetInfos.sort { budget1, budget2 in
                if budget1.status == .exceeded && budget2.status != .exceeded { return true }
                if budget1.status != .exceeded && budget2.status == .exceeded { return false }
                if budget1.status == .approachingLimit && budget2.status == .onTrack { return true }
                if budget1.status == .onTrack && budget2.status == .approachingLimit { return false }
                return false
            }
            
            print("Widget: Found \(transactions.count) transactions. Balance: \(balance), Today Spent: \(todaySpent), Budgets: \(budgetInfos.count)")
            return (balance, todaySpent, budgetInfos)
        } catch {
            // Log error for debugging
            print("Widget error fetching data: \(error.localizedDescription)")
            print("Error details: \(error)")
            // Return zeros if there's an error (widget will show $0.00)
            return (0, 0, [])
        }
    }
    
    private func calculateSpentAmount(for budget: BudgetData, transactions: [Transaction], calendar: Calendar) -> Decimal {
        // budget.period is stored as String ("Monthly" or "Custom")
        let isMonthly = budget.period == "Monthly"
        
        let relevantTransactions: [Transaction]
        
        if isMonthly {
            // Monthly budget: sum expenses from current month
            let now = Date()
            let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            relevantTransactions = transactions.filter { transaction in
                transaction.transactionKind == .expense &&
                transaction.date >= startOfMonth &&
                transaction.category == budget.categoryName
            }
        } else {
            // Custom period: use startDate and endDate
            let startDate = budget.startDate
            let endDate = budget.endDate ?? Date()
            relevantTransactions = transactions.filter { transaction in
                transaction.transactionKind == .expense &&
                transaction.date >= startDate &&
                transaction.date <= endDate &&
                transaction.category == budget.categoryName
            }
        }
        
        return relevantTransactions.reduce(Decimal(0)) { total, transaction in
            total + abs(transaction.amount)
        }
    }
    
    private func calculateBudgetStatus(spent: Decimal, budget: Decimal) -> BudgetStatus {
        guard budget > 0 else { return .onTrack }
        
        let percentage = Double(truncating: spent as NSDecimalNumber) / Double(truncating: budget as NSDecimalNumber)
        
        if percentage >= 1.0 {
            return .exceeded
        } else if percentage >= 0.8 {
            return .approachingLimit
        } else {
            return .onTrack
        }
    }
}

// MARK: - Widget Views

struct BalanceWidgetView: View {
    let entry: BalanceEntry
    @Environment(\.widgetFamily) var widgetFamily
    
    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        case .accessoryCircular:
            CircularWidgetView(entry: entry)
        case .accessoryRectangular:
            RectangularWidgetView(entry: entry)
        case .accessoryInline:
            InlineWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Home Screen Widgets

struct SmallWidgetView: View {
    let entry: BalanceEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with app name
            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundColor(.blue)
                    .font(.system(size: 14, weight: .semibold))
                Text("widget.appName".localized)
                    .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Balance section
            VStack(alignment: .leading, spacing: 4) {
                Text("widget.balance.title".localized)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
            
            Text(formatCurrency(entry.balance))
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
                    .minimumScaleFactor(0.7)
                .lineLimit(1)
            }
            
            Spacer()
            
            // Today's spending
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.15))
                        .frame(width: 24, height: 24)
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundColor(.red)
                        .font(.system(size: 12, weight: .semibold))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                Text("widget.todaySpent".localized)
                        .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
                    Text(formatCurrency(entry.todaySpent))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.red)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color(.systemBackground).opacity(0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(.systemGray5), lineWidth: 0.5)
            )
        }
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = entry.currencySymbol
        formatter.maximumFractionDigits = 2
        return formatter.string(from: amount as NSNumber) ?? "\(entry.currencySymbol)0.00"
    }
}

struct LargeWidgetView: View {
    let entry: BalanceEntry
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundColor(.blue)
                        .font(.system(size: 18, weight: .semibold))
                    Text("widget.appName".localized)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            
            // Balance and Today Spent
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("widget.balance.title".localized)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                        .frame(height: 16) // Fixed height to match Today label
                    
                    Text(formatCurrency(entry.balance))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("widget.todaySpent".localized)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    
                    Text(formatCurrency(entry.todaySpent))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Budgets Section
            if !entry.budgets.isEmpty {
                Divider()
                    .padding(.vertical, 4)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("widget.budgets".localized)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    
                    VStack(spacing: 10) {
                        ForEach(entry.budgets.prefix(3)) { budget in
                            BudgetRowView(budget: budget, currencySymbol: entry.currencySymbol)
                        }
                        
                        if entry.budgets.count > 3 {
                            Text(String(format: "widget.budgets.more".localized, entry.budgets.count - 3))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 4)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color(.systemBackground).opacity(0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(.systemGray5), lineWidth: 0.5)
            )
        }
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = entry.currencySymbol
        formatter.maximumFractionDigits = 2
        return formatter.string(from: amount as NSNumber) ?? "\(entry.currencySymbol)0.00"
    }
}

struct BudgetRowView: View {
    let budget: BudgetInfo
    let currencySymbol: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(budget.categoryName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Spacer()
                
                Text("\(formatCurrency(budget.spent)) / \(formatCurrency(budget.budget))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            // Progress bar
            progressBarView(spent: budget.spent, budget: budget.budget, status: budget.status)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(budget.status.color.opacity(0.1))
        .cornerRadius(8)
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = currencySymbol
        formatter.maximumFractionDigits = 0
        return formatter.string(from: amount as NSNumber) ?? "\(currencySymbol)0"
    }
    
    private func progressBarView(spent: Decimal, budget: Decimal, status: BudgetStatus) -> some View {
        let spentValue = abs(Double(truncating: spent as NSDecimalNumber))
        let budgetValue = Double(truncating: budget as NSDecimalNumber)
        let percentage = budgetValue > 0 ? min(1.0, max(0.0, spentValue / budgetValue)) : 0.0
        
        return GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.spendlystDivider.opacity(0.3))
                    .frame(height: 6)
                
                // Progress fill
                RoundedRectangle(cornerRadius: 3)
                    .fill(status.color)
                    .frame(width: geometry.size.width * percentage, height: 6)
            }
        }
        .frame(height: 6)
    }
}

struct MediumWidgetView: View {
    let entry: BalanceEntry
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "dollarsign.circle.fill")
                            .foregroundColor(.blue)
                            .font(.system(size: 16, weight: .semibold))
                        Text("widget.appName".localized)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                Spacer()
            }
            
            // Balance and Today Spent
            HStack(spacing: 16) {
                // Balance card
                VStack(alignment: .leading, spacing: 6) {
                    Text("widget.balance.title".localized)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    
                    Text(formatCurrency(entry.balance))
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Today's spending card
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(Color.red.opacity(0.15))
                                .frame(width: 24, height: 24)
                            Image(systemName: "arrow.up.circle.fill")
                                .foregroundColor(.red)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        
                        Text("widget.todaySpent".localized)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(0.5)
                    }
                    
                    Text(formatCurrency(entry.todaySpent))
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Selected Budget (first budget, or most important one)
            if let selectedBudget = entry.budgets.first {
                Divider()
                    .padding(.vertical, 2)
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(selectedBudget.categoryName)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        // Status indicator
                        HStack(spacing: 4) {
                            Circle()
                                .fill(selectedBudget.status.color)
                                .frame(width: 6, height: 6)
                            
                            Text(statusLocalized(selectedBudget.status))
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Budget progress
                    HStack(spacing: 8) {
                        Text("\(formatCurrency(selectedBudget.spent)) / \(formatCurrency(selectedBudget.budget))")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        // Progress bar
                        progressBarView(
                            spent: selectedBudget.spent,
                            budget: selectedBudget.budget,
                            status: selectedBudget.status
                        )
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color(.systemBackground).opacity(0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(.systemGray5), lineWidth: 0.5)
            )
        }
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = entry.currencySymbol
        formatter.maximumFractionDigits = 2
        return formatter.string(from: amount as NSNumber) ?? "\(entry.currencySymbol)0.00"
    }
    
    private func progressBarView(spent: Decimal, budget: Decimal, status: BudgetStatus) -> some View {
        let spentValue = abs(Double(truncating: spent as NSDecimalNumber))
        let budgetValue = Double(truncating: budget as NSDecimalNumber)
        let percentage = budgetValue > 0 ? min(1.0, max(0.0, spentValue / budgetValue)) : 0.0
        
        return GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(.systemGray5))
                    .frame(height: 4)
                
                // Progress fill
                RoundedRectangle(cornerRadius: 2)
                    .fill(status.color)
                    .frame(width: geometry.size.width * percentage, height: 4)
            }
        }
        .frame(width: 60, height: 4)
    }
}

// MARK: - Lock Screen Widgets

struct CircularWidgetView: View {
    let entry: BalanceEntry
    
    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            
            VStack(spacing: 2) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 10, weight: .semibold))
                
                Text(formatCurrency(entry.balance, compact: true))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }
    
    private func formatCurrency(_ amount: Decimal, compact: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = entry.currencySymbol
        formatter.maximumFractionDigits = compact ? 0 : 2
        
        if compact && abs(amount) >= 1000 {
            let value = Double(truncating: amount as NSNumber)
            if abs(value) >= 1_000_000 {
                return "\(entry.currencySymbol)\(String(format: "%.1fM", abs(value) / 1_000_000))"
            } else if abs(value) >= 1000 {
                return "\(entry.currencySymbol)\(String(format: "%.1fK", abs(value) / 1000))"
            }
        }
        
        // For circular widget, show compact format
        if abs(amount) < 1000 {
            return formatter.string(from: abs(amount) as NSNumber) ?? "\(entry.currencySymbol)0"
        }
        
        let value = Double(truncating: abs(amount) as NSNumber)
            if value >= 1_000_000 {
                return "\(entry.currencySymbol)\(String(format: "%.1fM", value / 1_000_000))"
            } else if value >= 1000 {
            return "\(entry.currencySymbol)\(String(format: "%.0fK", value / 1000))"
        }
        
        return formatter.string(from: abs(amount) as NSNumber) ?? "\(entry.currencySymbol)0"
    }
}

struct RectangularWidgetView: View {
    let entry: BalanceEntry
    
    var body: some View {
        HStack(spacing: 8) {
                Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(formatCurrency(entry.balance, compact: true))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("\(String(format: "widget.today.prefix".localized))\(formatCurrency(entry.todaySpent, compact: true))")
                    .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func formatCurrency(_ amount: Decimal, compact: Bool = true) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = entry.currencySymbol
        formatter.maximumFractionDigits = compact ? 0 : 2
        
        if compact && abs(amount) >= 1000 {
            let value = Double(truncating: abs(amount) as NSNumber)
            if value >= 1_000_000 {
                return "\(entry.currencySymbol)\(String(format: "%.1fM", value / 1_000_000))"
            } else if value >= 1000 {
                return "\(entry.currencySymbol)\(String(format: "%.0fK", value / 1000))"
            }
        }
        
        return formatter.string(from: abs(amount) as NSNumber) ?? "\(entry.currencySymbol)0"
    }
}

struct InlineWidgetView: View {
    let entry: BalanceEntry
    
    var body: some View {
        Label {
            Text(formatCurrency(entry.balance, compact: true))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
        } icon: {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 12, weight: .semibold))
        }
    }
    
    private func formatCurrency(_ amount: Decimal, compact: Bool = true) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = entry.currencySymbol
        formatter.maximumFractionDigits = compact ? 0 : 2
        
        if compact && abs(amount) >= 1000 {
            let value = Double(truncating: abs(amount) as NSNumber)
            if value >= 1_000_000 {
                return "\(entry.currencySymbol)\(String(format: "%.1fM", value / 1_000_000))"
            } else if value >= 1000 {
                return "\(entry.currencySymbol)\(String(format: "%.0fK", value / 1000))"
            }
        }
        
        return formatter.string(from: abs(amount) as NSNumber) ?? "\(entry.currencySymbol)0"
    }
}

// MARK: - Helper Functions

private func statusLocalized(_ status: BudgetStatus) -> String {
    switch status {
    case .onTrack:
        return "widget.status.onTrack".localized
    case .approachingLimit:
        return "widget.status.approachingLimit".localized
    case .exceeded:
        return "widget.status.exceeded".localized
    }
}

// MARK: - Widget Configuration

struct SpendlystWidget: Widget {
    let kind: String = "SpendlystWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BalanceProvider()) { entry in
            BalanceWidgetView(entry: entry)
        }
        .configurationDisplayName("widget.config.displayName".localized)
        .description("widget.config.description".localized)
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    SpendlystWidget()
} timeline: {
    BalanceEntry(date: Date(), balance: 1234.56, todaySpent: 45.00, currencySymbol: "$", budgets: [])
    BalanceEntry(date: Date(), balance: 890.12, todaySpent: 120.50, currencySymbol: "€", budgets: [])
}

