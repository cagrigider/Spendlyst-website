//
//  SettingsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showCategories: Bool = false
    @State private var showBudgets: Bool = false
    @State private var showNotifications: Bool = false
    @State private var showTutorial: Bool = false
    @State private var showLogoutAlert: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.spendlystBackground.ignoresSafeArea()
                settingsList
            }
            .navigationTitle("settings.title".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showNotifications = true }) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: Constants.IconSize.m, weight: .medium))
                            .foregroundColor(.spendlystTextPrimary)
                    }
                }
            }
            .sheet(isPresented: $showCategories) {
                CategoriesManagementView()
            }
            .sheet(isPresented: $showBudgets) {
                BudgetsView()
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsView()
            }
            .sheet(isPresented: $showTutorial) {
                TutorialView()
            }
            .alert("settings.logout.title".localized, isPresented: $showLogoutAlert) {
                Button("settings.logout.cancel".localized, role: .cancel) {}
                Button("settings.logout.confirm".localized, role: .destructive) {
                    viewModel.logout()
                }
            } message: {
                Text("settings.logout.message".localized)
            }
        }
    }
    
    private var settingsList: some View {
        ScrollView {
            VStack(spacing: Constants.Spacing.l) {
                headerSection
                // profileCard // Hidden for now
                // accountSection // Hidden for now
                appSection
                supportSection
                // logoutButton // Hidden for now
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.vertical, Constants.Padding.m)
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
            Text("settings.subtitle".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var profileCard: some View {
        HStack(spacing: Constants.Spacing.m) {
            ZStack {
                Circle()
                    .fill(Color.spendlystIconGray.opacity(0.2))
                    .frame(width: .buttonHeightXL, height: .buttonHeightXL)
                Image(systemName: "person.fill")
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.spendlystIconGray)
            }
            VStack(alignment: .leading, spacing: Constants.Spacing.xs) {
                Text(viewModel.userName)
                    .font(.spendlystHeadline)
                    .foregroundColor(.spendlystTextPrimary)
                Text(viewModel.userEmail)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.m)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                radius: Constants.Shadow.cardRadius,
                x: 0, y: Constants.Shadow.cardY)
    }
    
    private var accountSection: some View {
        SettingsSection(title: "settings.section.account".localized) {
            SettingsRow(
                icon: "person.fill",
                title: "settings.row.accountInfo".localized,
                action: {}
            )
            Divider()
                .background(Color.spendlystDivider)
            SettingsRow(
                icon: "bell.fill",
                title: "settings.row.notifications".localized,
                action: {},
                trailing: {
                    Toggle("", isOn: $viewModel.notificationsEnabled)
                        .labelsHidden()
                }
            )
        }
    }
    
    private var appSection: some View {
        SettingsSection(title: "settings.section.app".localized) {
            SettingsRow(
                icon: "paintpalette.fill",
                title: "settings.row.appTheme".localized,
                action: {},
                trailing: {
                    themeMenuView
                }
            )
            Divider()
                .background(Color.spendlystDivider)
            SettingsRow(
                icon: "lock.shield.fill",
                title: "App Lock", // Localize later
                action: {},
                trailing: {
                    Toggle("", isOn: Binding(
                        get: { viewModel.isAppLockEnabled },
                        set: { viewModel.toggleAppLock($0) }
                    ))
                    .labelsHidden()
                }
            )
            Divider()
                .background(Color.spendlystDivider)
            SettingsRow(
                icon: "folder.fill",
                title: "settings.row.categories".localized,
                action: { showCategories = true }
            )
            Divider()
                .background(Color.spendlystDivider)
            SettingsRow(
                icon: "budgetIcon",
                title: "settings.row.budgets".localized,
                action: { showBudgets = true },
                isImageAsset: true
            )
        }
    }
    
    private var supportSection: some View {
        SettingsSection(title: "settings.section.support".localized) {
            SettingsRow(
                icon: "questionmark.circle.fill",
                title: "settings.row.helpSupport".localized,
                action: { showTutorial = true }
            )
        }
    }
    
    private var themeMenuView: some View {
        Menu {
            ForEach(AppTheme.allCases, id: \.self) { theme in
                Button(action: {
                    viewModel.setTheme(theme)
                }) {
                    HStack {
                        Text(theme.displayName)
                            .font(.spendlystBody)
                        if viewModel.selectedTheme == theme {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: Constants.Spacing.xs) {
                Text(themeDisplayText)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                    .frame(width: 80, alignment: .trailing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .drawingGroup()
                Image(systemName: "chevron.down")
                    .font(.system(size: Constants.IconSize.xs, weight: .semibold))
                    .foregroundColor(.spendlystIconGray)
            }
            .contentShape(Rectangle())
            .drawingGroup()
        }
    }
    
    private var themeDisplayText: String {
        viewModel.selectedTheme.displayName
    }
    
    private var logoutButton: some View {
        Button(action: { showLogoutAlert = true }) {
            HStack(spacing: Constants.Spacing.s) {
                Image(systemName: "arrow.right.square.fill")
                    .font(.system(size: Constants.IconSize.m, weight: .medium))
                Text("settings.logout.button".localized)
                    .font(.spendlystSubheadline)
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red.opacity(0.1))
            .cornerRadius(Constants.CornerRadius.m)
        }
    }
}

#Preview {
    SettingsView()
}
