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
    
    var body: some View {
        makeTabView()
            .overlay(alignment: .bottom) {
                makeCenterButton()
            }
        .sheet(isPresented: $showAddExpense) {
            AddTransactionView()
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

            AnalyticsView()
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
    }

    private func makeCenterButton() -> some View {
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
