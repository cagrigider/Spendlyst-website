//
//  ExportOptionsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import SwiftUI
import UniformTypeIdentifiers

struct ExportOptionsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Binding var isPresented: Bool
    @Binding var isExporting: Bool
    @Binding var exportError: String?
    @Binding var exportedFileURL: URL?
    
    @State private var persistenceService: PersistenceService?
    @State private var selectedFormat: ExportFormat = .csv
    @State private var dateRange: DateRange = .all
    @State private var showFileExporter: Bool = false
    
    enum ExportFormat {
        case csv
        case pdf
        
        var displayName: String {
            switch self {
            case .csv: return "CSV"
            case .pdf: return "PDF"
            }
        }
    }
    
    enum DateRange: Equatable {
        case all
        case thisMonth
        case lastMonth
        case custom(start: Date, end: Date)
        
        var displayName: String {
            switch self {
            case .all: return "export.range.all".localized
            case .thisMonth: return "export.range.thisMonth".localized
            case .lastMonth: return "export.range.lastMonth".localized
            case .custom: return "export.range.custom".localized
            }
        }
        
        static func == (lhs: DateRange, rhs: DateRange) -> Bool {
            switch (lhs, rhs) {
            case (.all, .all), (.thisMonth, .thisMonth), (.lastMonth, .lastMonth):
                return true
            case (.custom(let lStart, let lEnd), .custom(let rStart, let rEnd)):
                return lStart == rStart && lEnd == rEnd
            default:
                return false
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                
                if isExporting {
                    ProgressView("export.exporting".localized)
                        .font(.spendlystBody)
                } else {
                    ScrollView {
                        VStack(spacing: Constants.Spacing.l) {
                            formatSelectionSection
                            dateRangeSection
                            exportButton
                        }
                        .padding(.horizontal, Constants.Padding.l)
                        .padding(.vertical, Constants.Padding.m)
                    }
                }
            }
            .navigationTitle("export.title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("general.cancel".localized) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Set model context when view appears
                if persistenceService == nil {
                    persistenceService = PersistenceService(modelContext: modelContext)
                }
            }
            .fileExporter(
                isPresented: $showFileExporter,
                document: exportedFileURL.map { ExportedFile(url: $0) },
                contentType: selectedFormat == .csv ? .commaSeparatedText : .pdf,
                defaultFilename: "spendlyst_export"
            ) { result in
                switch result {
                case .success(let url):
                    print("File saved to: \(url)")
                    dismiss()
                case .failure(let error):
                    exportError = String(format: "export.error.saveFailed".localized, error.localizedDescription)
                }
                exportedFileURL = nil
                showFileExporter = false
            }
        }
    }
    
    private var formatSelectionSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("export.format".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            
            HStack(spacing: Constants.Spacing.m) {
                formatButton(format: .csv, isSelected: selectedFormat == .csv)
                formatButton(format: .pdf, isSelected: selectedFormat == .pdf)
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
    }
    
    private func formatButton(format: ExportFormat, isSelected: Bool) -> some View {
        Button(action: { selectedFormat = format }) {
            VStack(spacing: Constants.Spacing.s) {
                Image(systemName: format == .csv ? "doc.text.fill" : "doc.fill")
                    .font(.system(size: 32))
                    .foregroundColor(isSelected ? .white : .spendlystTextSecondary)
                
                Text(format.displayName)
                    .font(.spendlystSubheadline)
                    .foregroundColor(isSelected ? .white : .spendlystTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.spendlystPrimary : Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.m)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                    .stroke(isSelected ? Color.spendlystPrimary : Color.spendlystDivider, lineWidth: 1)
            )
        }
    }
    
    private var dateRangeSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("export.dateRange".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            
            VStack(spacing: Constants.Spacing.s) {
                dateRangeButton(.all)
                dateRangeButton(.thisMonth)
                dateRangeButton(.lastMonth)
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
    }
    
    private func dateRangeButton(_ range: DateRange) -> some View {
        Button(action: { dateRange = range }) {
            HStack {
                Text(range.displayName)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextPrimary)
                
                Spacer()
                
                if dateRange == range {
                    Image(systemName: "checkmark")
                        .foregroundColor(.spendlystPrimary)
                }
            }
            .padding()
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.s)
        }
    }
    
    private var exportButton: some View {
        Button(action: performExport) {
            Text("export.button".localized)
                .font(.spendlystSubheadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.spendlystPrimary)
                .cornerRadius(Constants.CornerRadius.m)
        }
        .disabled(isExporting)
    }
    
    private func performExport() {
        guard let persistenceService = persistenceService else {
            exportError = "export.error.serviceUnavailable".localized
            return
        }
        
        isExporting = true
        exportError = nil
        
        Task {
            do {
                let transactions = fetchTransactions(persistenceService: persistenceService)
                let categories = persistenceService.fetchCategories()
                
                let fileURL: URL
                switch selectedFormat {
                case .csv:
                    fileURL = try await ExportService.shared.exportToCSV(
                        transactions: transactions,
                        categories: categories
                    )
                case .pdf:
                    let (startDate, endDate) = getDateRange()
                    fileURL = try await ExportService.shared.exportToPDF(
                        transactions: transactions,
                        categories: categories,
                        startDate: startDate,
                        endDate: endDate
                    )
                }
                
                await MainActor.run {
                    exportedFileURL = fileURL
                    isExporting = false
                    showFileExporter = true
                }
            } catch {
                await MainActor.run {
                    exportError = String(format: "export.error.exportFailed".localized, error.localizedDescription)
                    isExporting = false
                }
            }
        }
    }
    
    private func fetchTransactions(persistenceService: PersistenceService) -> [Transaction] {
        let (startDate, endDate) = getDateRange()
        return persistenceService.fetchTransactions(
            startDate: startDate,
            endDate: endDate
        )
    }
    
    private func getDateRange() -> (start: Date?, end: Date?) {
        let calendar = Calendar.current
        let now = Date()
        
        switch dateRange {
        case .all:
            return (nil, nil)
        case .thisMonth:
            if let monthStart = calendar.dateInterval(of: .month, for: now)?.start {
                return (monthStart, now)
            }
            return (nil, nil)
        case .lastMonth:
            if let lastMonth = calendar.date(byAdding: .month, value: -1, to: now),
               let monthStart = calendar.dateInterval(of: .month, for: lastMonth)?.start,
               let monthEnd = calendar.dateInterval(of: .month, for: lastMonth)?.end {
                return (monthStart, monthEnd)
            }
            return (nil, nil)
        case .custom(let start, let end):
            return (start, end)
        }
    }
}

struct ExportedFile: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText, .pdf] }
    
    var url: URL
    
    init(url: URL) {
        self.url = url
    }
    
    init(configuration: ReadConfiguration) throws {
        // Not needed for export
        throw NSError(domain: "ExportError", code: -1)
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = try Data(contentsOf: url)
        return FileWrapper(regularFileWithContents: data)
    }
}
