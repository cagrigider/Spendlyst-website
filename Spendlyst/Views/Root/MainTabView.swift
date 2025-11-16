//
//  MainTabView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI
import UIKit

enum MainTab: Int {
    case dashboard = 0
    case transactions = 1
    case analytics = 2
    case profile = 3
}

struct MainTabView: View {
    @State private var selected: MainTab = .dashboard
    @State private var showAddExpense: Bool = false
    @State private var isKeyboardVisible: Bool = false
    
    var body: some View {
        ZStack {
            makeTabView()

            // Center add button floating above default TabView
            makeCenterButton()
        }
        .sheet(isPresented: $showAddExpense) {
            AddTransactionView()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            isKeyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isKeyboardVisible = false
            }
        }
    }

    private func makeTabView() -> some View {
        TabView(selection: $selected) {
            DashboardHomeView()
                .tabItem {
                    Image(systemName: "house")
                    Text("tabs.dashboard".localized)
                }
                .tag(MainTab.dashboard)

            TransactionsListView()
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("tabs.transactions".localized)
                }
                .tag(MainTab.transactions)

            AnalyticsPlaceholderView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("tabs.analytics".localized)
                }
                .tag(MainTab.analytics)

            ProfilePlaceholderView()
                .tabItem {
                    Image(systemName: "person.crop.circle")
                    Text("tabs.profile".localized)
                }
                .tag(MainTab.profile)
        }
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()

            // Use your app background instead of systemBackground
            appearance.backgroundColor = UIColor(Color.spendlystBackground)

            // Colors
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor.systemGray
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.systemGray
            ]

            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.spendlystPrimary)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color.spendlystPrimary)
            ]

            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    private func makeCenterButton() -> some View {
        VStack {
            Spacer()
            Button(action: { showAddExpense = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: .buttonHeightM, height: .buttonHeightM)
                    .background(Circle().fill(Color.spendlystPrimary))
                    .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                            radius: Constants.Shadow.cardRadius,
                            x: 0, y: Constants.Shadow.cardY)
            }
            .padding(.bottom, .spacingL)
            .opacity(isKeyboardVisible ? 0 : 1)
            .allowsHitTesting(!isKeyboardVisible)
        }
    }
}

private struct TransactionsPlaceholderView: View {
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            Text("tabs.transactions".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
        }
    }
}

private struct AnalyticsPlaceholderView: View {
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            Text("tabs.analytics".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
        }
    }
}

private struct ProfilePlaceholderView: View {
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            Text("tabs.profile".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
        }
    }
}

#Preview {
    MainTabView()
}
