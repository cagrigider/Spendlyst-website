//
//  HomeView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        ZStack {
            Color.spendlystBackground
                .ignoresSafeArea()
            
            VStack {
                Text("Home Screen")
                    .font(.spendlystTitle)
                    .foregroundColor(.spendlystTextPrimary)
                
                Text("Coming soon...")
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                    .padding(.top, .spacingS)
            }
        }
    }
}

#Preview {
    HomeView()
}

