//
//  LockView.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import SwiftUI

struct LockView: View {
    @ObservedObject var biometricService = BiometricService.shared
    
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.spendlystPrimary)
                
                Text("lock.title".localized)
                    .font(.spendlystTitle)
                    .foregroundColor(.spendlystTextPrimary)
                
                Text("lock.subtitle".localized)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
                
                Button(action: {
                    biometricService.authenticate()
                }) {
                    Label("lock.button".localized, systemImage: "faceid")
                        .font(.spendlystSubheadline)
                        .padding()
                        .frame(maxWidth: 200)
                        .background(Color.spendlystPrimary)
                        .foregroundColor(.white)
                        .cornerRadius(Constants.CornerRadius.l)
                }
                .padding(.top, 20)
            }
            .padding()
        }
    }
}

#Preview {
    LockView()
}
