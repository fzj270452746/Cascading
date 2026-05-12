import Foundation

final class ResonanceScanner {

    private let minimumClusterSize = 3

    func findResonantClusters(in field: [[ParticleVariant]], rule: PropagationRule) -> [[(Int, Int)]] {
        switch rule {
        case .lineBased:    return scanLinear(in: field)
        case .clusterMatch: return scanContiguous(in: field)
        case .waysToWin:    return scanAdjacency(in: field)
        }
    }

    private func scanLinear(in field: [[ParticleVariant]]) -> [[(Int, Int)]] {
        guard !field.isEmpty, !field[0].isEmpty else { return [] }
        let rows = field.count
        let cols = field[0].count
        var result: [[(Int, Int)]] = []

        for row in 0..<rows {
            var run: [(Int, Int)] = []
            for col in 0..<cols {
                if let last = run.last, field[row][col] == field[last.0][last.1] {
                    run.append((row, col))
                } else {
                    if run.count >= minimumClusterSize { result.append(run) }
                    run = [(row, col)]
                }
            }
            if run.count >= minimumClusterSize { result.append(run) }
        }

        for col in 0..<cols {
            var run: [(Int, Int)] = []
            for row in 0..<rows {
                if let last = run.last, field[row][col] == field[last.0][last.1] {
                    run.append((row, col))
                } else {
                    if run.count >= minimumClusterSize { result.append(run) }
                    run = [(row, col)]
                }
            }
            if run.count >= minimumClusterSize { result.append(run) }
        }

        return deduplicated(result)
    }

    private func scanContiguous(in field: [[ParticleVariant]]) -> [[(Int, Int)]] {
        guard !field.isEmpty, !field[0].isEmpty else { return [] }
        let rows = field.count
        let cols = field[0].count
        var visited = Array(repeating: Array(repeating: false, count: cols), count: rows)
        var result: [[(Int, Int)]] = []

        func flood(from origin: (Int, Int), target: ParticleVariant) -> [(Int, Int)] {
            var cluster: [(Int, Int)] = []
            var stack: [(Int, Int)] = [origin]
            let dirs = [(0, 1), (0, -1), (1, 0), (-1, 0)]
            while let cur = stack.popLast() {
                let (r, c) = cur
                guard r >= 0, r < rows, c >= 0, c < cols,
                      !visited[r][c], field[r][c] == target else { continue }
                visited[r][c] = true
                cluster.append(cur)
                dirs.forEach { stack.append((r + $0.0, c + $0.1)) }
            }
            return cluster
        }

        for row in 0..<rows {
            for col in 0..<cols where !visited[row][col] {
                let cluster = flood(from: (row, col), target: field[row][col])
                if cluster.count >= minimumClusterSize { result.append(cluster) }
            }
        }
        return result
    }

    private func scanAdjacency(in field: [[ParticleVariant]]) -> [[(Int, Int)]] {
        guard !field.isEmpty, !field[0].isEmpty else { return [] }
        let rows = field.count
        let cols = field[0].count
        var result: [[(Int, Int)]] = []

        for row in 0..<rows {
            guard cols > 0 else { continue }
            var positions: [(Int, Int)] = [(row, 0)]
            let anchor = field[row][0]
            for col in 1..<cols {
                if field[row][col] == anchor {
                    positions.append((row, col))
                } else {
                    if positions.count >= minimumClusterSize { result.append(positions) }
                    positions = [(row, col)]
                    break
                }
            }
            if positions.count >= minimumClusterSize { result.append(positions) }
        }
        return result
    }

    private func deduplicated(_ clusters: [[(Int, Int)]]) -> [[(Int, Int)]] {
        var seen = Set<String>()
        var out: [[(Int, Int)]] = []
        for cluster in clusters {
            let key = cluster.map { "\($0.0),\($0.1)" }.sorted().joined(separator: ";")
            if seen.insert(key).inserted { out.append(cluster) }
        }
        return out
    }
}

// Backward-compatible alias
typealias BountyDetector = ResonanceScanner
extension ResonanceScanner {
    func scanForWinningClusters(in lattice: [[ParticleVariant]], rule: PropagationRule) -> [[(Int, Int)]] {
        findResonantClusters(in: lattice, rule: rule)
    }
}
