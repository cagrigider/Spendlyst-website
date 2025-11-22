//
//  WidgetLocalizable.swift
//  SpendlystWidget
//
//  Created by Gider, Cagri on 21.11.2025.
//

import Foundation

extension String {
    var localized: String {
        // Try to get from main app bundle first
        guard let bundle = Bundle(identifier: "com.spendlyst.app") else {
            // Fall back to widget bundle
            let localizedString = NSLocalizedString(self, bundle: Bundle.main, comment: "")
            return localizedString != self ? localizedString : self
        }


        let localizedString = bundle.localizedString(forKey: self, value: nil, table: nil)
        return localizedString
    }
}
