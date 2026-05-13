//
//  InsightSummary.swift
//  Cascading
//
//  Human-readable analysis generated from simulation metrics.
//

import Foundation

struct InsightSummary: Codable {
    let title: String
    let highlights: [String]

    var combinedText: String {
        ([title] + highlights.map { "• \($0)" }).joined(separator: "\n")
    }
}
