//
//  ExportService.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import Foundation
import SwiftUI
import PDFKit

@MainActor
class ExportService {
    static let shared = ExportService()
    
    private init() {}
    
    // MARK: - CSV Export
    
    func exportToCSV(transactions: [Transaction], categories: [CategoryData]) async throws -> URL {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.locale = LocaleManager.shared.preferredLocale
        
        let currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.currencyCode = LocaleManager.shared.preferredCurrencyCode
        currencyFormatter.maximumFractionDigits = 2
        
        var csvContent = "Date,Type,Category,Amount,Description\n"
        
        for transaction in transactions.sorted(by: { $0.date > $1.date }) {
            let dateString = dateFormatter.string(from: transaction.date)
            let type = transaction.transactionKind == .expense ? "Expense" : "Income"
            let category = transaction.category ?? "Uncategorized"
            let amount = currencyFormatter.string(from: transaction.amount as NSNumber) ?? "\(transaction.amount)"
            let note = transaction.note ?? ""

            // Escape commas and quotes in CSV
            let escapedNote = note.replacingOccurrences(of: "\"", with: "\"\"")

            csvContent += "\(dateString),\(type),\(category),\(amount),\"\(escapedNote)\"\n"
        }
        
        // Create temporary file
        let fileName = "spendlyst_export_\(Date().timeIntervalSince1970).csv"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        try csvContent.write(to: tempURL, atomically: true, encoding: .utf8)
        
        return tempURL
    }
    
    // MARK: - PDF Export
    
    func exportToPDF(transactions: [Transaction], categories: [CategoryData], startDate: Date? = nil, endDate: Date? = nil) async throws -> URL {
        let pdfMetaData = [
            kCGPDFContextCreator: "Spendlyst",
            kCGPDFContextAuthor: "Spendlyst App",
            kCGPDFContextTitle: "Transaction Report"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0 // US Letter width in points
        let pageHeight = 11.0 * 72.0 // US Letter height in points
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        dateFormatter.locale = LocaleManager.shared.preferredLocale
        
        let currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.currencyCode = LocaleManager.shared.preferredCurrencyCode
        currencyFormatter.maximumFractionDigits = 2
        
        let data = try await renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 60
            let margin: CGFloat = 72
            let contentWidth = pageWidth - (margin * 2)
            
            // Title
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.label
            ]
            let title = "Transaction Report"
            let titleSize = title.size(withAttributes: titleAttributes)
            title.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
            yPosition += titleSize.height + 20
            
            // Date range
            if let startDate = startDate, let endDate = endDate {
                let dateRangeAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.secondaryLabel
                ]
                let dateRange = "\(dateFormatter.string(from: startDate)) - \(dateFormatter.string(from: endDate))"
                dateRange.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: dateRangeAttributes)
                yPosition += 20
            }
            
            yPosition += 20
            
            // Summary
            let expenses = transactions.filter { $0.transactionKind == .expense }
            let income = transactions.filter { $0.transactionKind == .income }
            let totalExpenses = expenses.reduce(Decimal(0)) { $0 + abs($1.amount) }
            let totalIncome = income.reduce(Decimal(0)) { $0 + abs($1.amount) }
            let balance = totalIncome - totalExpenses
            
            let summaryAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.label
            ]
            
            let summaryLines = [
                "Total Income: \(currencyFormatter.string(from: totalIncome as NSNumber) ?? "0")",
                "Total Expenses: \(currencyFormatter.string(from: totalExpenses as NSNumber) ?? "0")",
                "Balance: \(currencyFormatter.string(from: balance as NSNumber) ?? "0")"
            ]
            
            for line in summaryLines {
                let lineSize = line.size(withAttributes: summaryAttributes)
                line.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: summaryAttributes)
                yPosition += lineSize.height + 8
            }
            
            yPosition += 20
            
            // Transactions table header
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 12),
                .foregroundColor: UIColor.label
            ]
            
            let headers = ["Date", "Type", "Category", "Amount"]
            let columnWidths: [CGFloat] = [120, 80, 120, 100]
            var xPosition = margin
            
            for (index, header) in headers.enumerated() {
                header.draw(at: CGPoint(x: xPosition, y: yPosition), withAttributes: headerAttributes)
                xPosition += columnWidths[index]
            }
            
            yPosition += 20
            
            // Draw line under header
            context.cgContext.setStrokeColor(UIColor.separator.cgColor)
            context.cgContext.setLineWidth(1.0)
            context.cgContext.move(to: CGPoint(x: margin, y: yPosition))
            context.cgContext.addLine(to: CGPoint(x: pageWidth - margin, y: yPosition))
            context.cgContext.strokePath()
            
            yPosition += 10
            
            // Transactions
            let rowAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10),
                .foregroundColor: UIColor.label
            ]
            
            let sortedTransactions = transactions.sorted(by: { $0.date > $1.date })
            
            for transaction in sortedTransactions {
                // Check if we need a new page
                if yPosition > pageHeight - 60 {
                    context.beginPage()
                    yPosition = 60
                }
                
                let dateString = dateFormatter.string(from: transaction.date)
                let type = transaction.transactionKind == .expense ? "Expense" : "Income"
                let category = transaction.category ?? "Uncategorized"
                let amount = currencyFormatter.string(from: transaction.amount as NSNumber) ?? "\(transaction.amount)"
                
                let rowData = [dateString, type, category, amount]
                xPosition = margin
                
                for (index, data) in rowData.enumerated() {
                    data.draw(at: CGPoint(x: xPosition, y: yPosition), withAttributes: rowAttributes)
                    xPosition += columnWidths[index]
                }
                
                yPosition += 15
            }
        }
        
        // Create temporary file
        let fileName = "spendlyst_export_\(Date().timeIntervalSince1970).pdf"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        try data.write(to: tempURL)
        
        return tempURL
    }
}

