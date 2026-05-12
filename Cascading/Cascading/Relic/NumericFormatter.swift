//
//  NumericFormatter.swift
//  Cascading
//
//  Utility for formatting numeric values consistently.
//

import Foundation

enum NumericFormatter {

    static func currency(_ value: Double, fractionalDigits: Int = 2) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = ""
        formatter.minimumFractionDigits = fractionalDigits
        formatter.maximumFractionDigits = fractionalDigits
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.\(fractionalDigits)f", value)
    }

    static func percentage(_ value: Double, fractionalDigits: Int = 1) -> String {
        String(format: "%.\(fractionalDigits)f%%", value * 100)
    }

    static func decimal(_ value: Double, fractionalDigits: Int = 2) -> String {
        String(format: "%.\(fractionalDigits)f", value)
    }

    static func compactCount(_ value: Int) -> String {
        if value >= 1_000_000 { return "\(value / 1_000_000).\((value % 1_000_000) / 100_000)M" }
        if value >= 1_000 { return "\(value / 1_000).\((value % 1_000) / 100)K" }
        return "\(value)"
    }
}
