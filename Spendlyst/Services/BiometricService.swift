//
//  BiometricService.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import LocalAuthentication
import SwiftUI
import Combine

class BiometricService: ObservableObject {
    static let shared = BiometricService()
    
    @Published var isLocked: Bool = false
    @Published var isBiometricAvailable: Bool = false
    
    // Storage key for user preference
    private let kAppLockEnabled = "kAppLockEnabled"
    
    var isAppLockEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: kAppLockEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: kAppLockEnabled) }
    }
    
    init() {
        checkAvailability()
        if isAppLockEnabled {
            isLocked = true
        }
    }
    
    func checkAvailability() {
        let context = LAContext()
        var error: NSError?
        // Check if we can do biometrics (for showing UI hints)
        isBiometricAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    func authenticate() {
        guard isAppLockEnabled else {
            isLocked = false
            return
        }
        
        let context = LAContext()
        let reason = "Unlock Spendlyst to access your finances."
        
        // Use .deviceOwnerAuthentication to allow Passcode fallback if Biometrics fail
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.isLocked = false
                } else {
                    // Auth failed
                    print("Authentication failed: \(String(describing: error))")
                }
            }
        }
    }
    
    func lockApp() {
        if isAppLockEnabled {
            isLocked = true
        }
    }
}
