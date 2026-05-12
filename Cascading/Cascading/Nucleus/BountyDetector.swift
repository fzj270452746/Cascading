//
//  BountyDetector.swift
//  Cascading
//
//  Detects winning symbol combinations in the lattice grid.
//

import Foundation

final class BountyDetector {

    private let minimumMatchedSymbols = 3

    func scanForWinningClusters(in lattice: [[GlyphToken]], rule: EliminationRule) -> [[(Int, Int)]] {
        switch rule {
        case .lineBased:   return detectLineBasedWins(in: lattice)
        case .clusterMatch: return detectClusterWins(in: lattice)
        case .waysToWin:   return detectWaysWins(in: lattice)
        }
    }

    // MARK: - Line-based detection (horizontal / vertical)
    private func detectLineBasedWins(in lattice: [[GlyphToken]]) -> [[(Int, Int)]] {
        guard !lattice.isEmpty, !lattice[0].isEmpty else { return [] }
        let rows = lattice.count
        let cols = lattice[0].count
        var winningPositions: [[(Int, Int)]] = []

        // Horizontal scan
        for row in 0..<rows {
            var streak: [(Int, Int)] = []
            for col in 0..<cols {
                if let last = streak.last {
                    if lattice[row][col] == lattice[last.0][last.1] {
                        streak.append((row, col))
                    } else {
                        if streak.count >= minimumMatchedSymbols { winningPositions.append(streak) }
                        streak = [(row, col)]
                    }
                } else {
                    streak = [(row, col)]
                }
            }
            if streak.count >= minimumMatchedSymbols { winningPositions.append(streak) }
        }

        // Vertical scan
        for col in 0..<cols {
            var streak: [(Int, Int)] = []
            for row in 0..<rows {
                if let last = streak.last {
                    if lattice[row][col] == lattice[last.0][last.1] {
                        streak.append((row, col))
                    } else {
                        if streak.count >= minimumMatchedSymbols { winningPositions.append(streak) }
                        streak = [(row, col)]
                    }
                } else {
                    streak = [(row, col)]
                }
            }
            if streak.count >= minimumMatchedSymbols { winningPositions.append(streak) }
        }

        return deduplicatedPositions(winningPositions)
    }

    // MARK: - Cluster detection (contiguous adjacency)
    private func detectClusterWins(in lattice: [[GlyphToken]]) -> [[(Int, Int)]] {
        guard !lattice.isEmpty, !lattice[0].isEmpty else { return [] }
        let rows = lattice.count
        let cols = lattice[0].count
        var visited = Array(repeating: Array(repeating: false, count: cols), count: rows)
        var winningPositions: [[(Int, Int)]] = []

        func floodFill(from origin: (Int, Int), target: GlyphToken) -> [(Int, Int)] {
            var cluster: [(Int, Int)] = []
            var stack: [(Int, Int)] = [origin]
            let directions = [(0, 1), (0, -1), (1, 0), (-1, 0)]

            while let current = stack.popLast() {
                let (r, c) = current
                guard r >= 0, r < rows, c >= 0, c < cols,
                      !visited[r][c], lattice[r][c] == target else { continue }
                visited[r][c] = true
                cluster.append(current)
                for (dr, dc) in directions {
                    stack.append((r + dr, c + dc))
                }
            }
            return cluster
        }

        for row in 0..<rows {
            for col in 0..<cols where !visited[row][col] {
                let cluster = floodFill(from: (row, col), target: lattice[row][col])
                if cluster.count >= minimumMatchedSymbols {
                    winningPositions.append(cluster)
                }
            }
        }

        return winningPositions
    }

    // MARK: - Ways-to-win (left-to-right adjacent)
    private func detectWaysWins(in lattice: [[GlyphToken]]) -> [[(Int, Int)]] {
        guard !lattice.isEmpty, !lattice[0].isEmpty else { return [] }
        let rows = lattice.count
        let cols = lattice[0].count
        var winningPositions: [[(Int, Int)]] = []

        for row in 0..<rows {
            guard cols > 0 else { continue }
            var positions: [(Int, Int)] = [(row, 0)]
            let anchor = lattice[row][0]

            for col in 1..<cols {
                if lattice[row][col] == anchor {
                    positions.append((row, col))
                } else {
                    if positions.count >= minimumMatchedSymbols {
                        winningPositions.append(positions)
                    }
                    positions = [(row, col)]
                    break
                }
            }
            if positions.count >= minimumMatchedSymbols {
                winningPositions.append(positions)
            }
        }

        return winningPositions
    }

    private func deduplicatedPositions(_ clusters: [[(Int, Int)]]) -> [[(Int, Int)]] {
        var seen = Set<String>()
        var result: [[(Int, Int)]] = []
        for cluster in clusters {
            let key = cluster.map { "\($0.0),\($0.1)" }.sorted().joined(separator: ";")
            if !seen.contains(key) {
                seen.insert(key)
                result.append(cluster)
            }
        }
        return result
    }
}
