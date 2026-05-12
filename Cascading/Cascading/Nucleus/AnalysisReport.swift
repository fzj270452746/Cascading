import Foundation

struct AnalysisReport: Codable {
    let totalSamples: Int
    let seedEnergy: Double
    let totalAmplitude: Double
    let meanPropagationDepth: Double
    let peakPropagationDepth: Int
    let resonanceRate: Double
    let deepCascadeRate: Double
    let cascadeIndex: Double
    let energyReturnRatio: Double
    let depthDistribution: [Int: Double]
    let cascadeAmplitudeShare: Double
    let meanAmplification: Double
    let peakSingleRunAmplitude: Double
    let representativeAmplitudeSequence: [Int]

    var formattedReturnRatio: String {
        String(format: "%.2f%%", energyReturnRatio * 100)
    }

    var formattedResonanceRate: String {
        String(format: "%.1f%%", resonanceRate * 100)
    }

    var formattedDeepCascadeRate: String {
        String(format: "%.1f%%", deepCascadeRate * 100)
    }

    var formattedMeanDepth: String {
        String(format: "%.2f", meanPropagationDepth)
    }

    var depthTierPartition: DepthTierPartition {
        let shallow = (depthDistribution[1] ?? 0) + (depthDistribution[2] ?? 0)
        let mid     = (depthDistribution[3] ?? 0) + (depthDistribution[4] ?? 0) + (depthDistribution[5] ?? 0)
        let deep    = depthDistribution.filter { $0.key >= 6 }.reduce(0) { $0 + $1.value }
        return DepthTierPartition(shallow: shallow, mid: mid, deep: deep)
    }
}

struct DepthTierPartition {
    let shallow: Double
    let mid: Double
    let deep: Double
}

// Backward-compatible alias
typealias MetricsManifest = AnalysisReport
extension AnalysisReport {
    var totalIterations: Int { totalSamples }
    var baseWagerAmount: Double { seedEnergy }
    var aggregatePrize: Double { totalAmplitude }
    var meanTorrentLength: Double { meanPropagationDepth }
    var peakTorrentLength: Int { peakPropagationDepth }
    var burstFrequency: Double { resonanceRate }
    var largeCascadeFrequency: Double { deepCascadeRate }
    var detonationIndex: Double { cascadeIndex }
    var torrentReturnRatio: Double { energyReturnRatio }
    var chainLengthDistribution: [Int: Double] { depthDistribution }
    var cascadePrizeContribution: Double { cascadeAmplitudeShare }
    var peakSingleIterationPrize: Double { peakSingleRunAmplitude }
    var representativeAmplificationSequence: [Int] { representativeAmplitudeSequence }
    var formattedBurstFrequency: String { formattedResonanceRate }
    var formattedLargeCascadeRate: String { formattedDeepCascadeRate }
    var formattedMeanTorrentLength: String { formattedMeanDepth }
    var tieredDistribution: ChainTierPartition {
        let t = depthTierPartition
        return ChainTierPartition(fleeting: t.shallow, moderate: t.mid, prolonged: t.deep)
    }

    init(totalIterations: Int, baseWagerAmount: Double, aggregatePrize: Double,
         meanTorrentLength: Double, peakTorrentLength: Int, burstFrequency: Double,
         largeCascadeFrequency: Double, detonationIndex: Double, torrentReturnRatio: Double,
         chainLengthDistribution: [Int: Double], cascadePrizeContribution: Double,
         meanAmplification: Double, peakSingleIterationPrize: Double,
         representativeAmplificationSequence: [Int]) {
        self.totalSamples = totalIterations
        self.seedEnergy = baseWagerAmount
        self.totalAmplitude = aggregatePrize
        self.meanPropagationDepth = meanTorrentLength
        self.peakPropagationDepth = peakTorrentLength
        self.resonanceRate = burstFrequency
        self.deepCascadeRate = largeCascadeFrequency
        self.cascadeIndex = detonationIndex
        self.energyReturnRatio = torrentReturnRatio
        self.depthDistribution = chainLengthDistribution
        self.cascadeAmplitudeShare = cascadePrizeContribution
        self.meanAmplification = meanAmplification
        self.peakSingleRunAmplitude = peakSingleIterationPrize
        self.representativeAmplitudeSequence = representativeAmplificationSequence
    }
}

struct ChainTierPartition {
    let fleeting: Double
    let moderate: Double
    let prolonged: Double
}
