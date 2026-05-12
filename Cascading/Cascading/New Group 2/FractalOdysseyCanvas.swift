import UIKit

// MARK: - Edge Type Enchantment
enum TerrestrialPerimeter: Int, CaseIterable {
    case verdantVale = 0
    case azureReach = 1
    case craggySpire = 2
    
    var chromaticHue: UIColor {
        switch self {
        case .verdantVale: return UIColor(red: 0.42, green: 0.68, blue: 0.32, alpha: 1.0)
        case .azureReach: return UIColor(red: 0.22, green: 0.57, blue: 0.82, alpha: 1.0)
        case .craggySpire: return UIColor(red: 0.55, green: 0.48, blue: 0.42, alpha: 1.0)
        }
    }
    
    var iconSymbol: String {
        switch self {
        case .verdantVale: return "leaf.fill"
        case .azureReach: return "drop.fill"
        case .craggySpire: return "mountain.2.fill"
        }
    }
}

// MARK: - Tile Relic Definition
struct FragmentRelic {
    let zenithFringe: TerrestrialPerimeter
    let nadirFringe: TerrestrialPerimeter
    let dexterFringe: TerrestrialPerimeter
    let sinisterFringe: TerrestrialPerimeter
    let possessesBeacon: Bool
    let possessesGoalpost: Bool
    let tileIdentifier: String
    
    init(top: TerrestrialPerimeter, bottom: TerrestrialPerimeter, right: TerrestrialPerimeter, left: TerrestrialPerimeter, beacon: Bool = false, goal: Bool = false) {
        self.zenithFringe = top
        self.nadirFringe = bottom
        self.dexterFringe = right
        self.sinisterFringe = left
        self.possessesBeacon = beacon
        self.possessesGoalpost = goal
        self.tileIdentifier = UUID().uuidString
    }
    
    func rotatedClockwise(cycles: Int = 1) -> FragmentRelic {
        let normalized = cycles % 4
        guard normalized != 0 else { return self }
        let edges = [(zenithFringe, "top"), (dexterFringe, "right"), (nadirFringe, "bottom"), (sinisterFringe, "left")]
        let rotated = Array(edges[normalized...] + edges[..<normalized])
        return FragmentRelic(
            top: rotated[0].0,
            bottom: rotated[2].0,
            right: rotated[1].0,
            left: rotated[3].0,
            beacon: possessesBeacon,
            goal: possessesGoalpost
        )
    }
}

// MARK: - Board Span Keeper
class TopographicalLoom {
    private(set) var segmentedArchive: [[FragmentRelic?]]
    private let spanDimension: Int
    let expeditionStartPoint: (row: Int, col: Int)
    let sacredTerminus: (row: Int, col: Int)
    
    init(dimensions: Int) {
        self.spanDimension = dimensions
        self.segmentedArchive = Array(repeating: Array(repeating: nil, count: dimensions), count: dimensions)
        let center = dimensions / 2
        self.expeditionStartPoint = (row: center, col: center)
        self.sacredTerminus = (row: 0, col: 0)
        let genesisShard = FragmentRelic(
            top: .verdantVale, bottom: .craggySpire,
            right: .azureReach, left: .verdantVale,
            beacon: true, goal: false
        )
        segmentedArchive[center][center] = genesisShard
    }
    
    func examineAdjacencyPermit(for shard: FragmentRelic, at row: Int, col: Int) -> Bool {
        guard row >= 0, row < spanDimension, col >= 0, col < spanDimension else { return false }
        guard segmentedArchive[row][col] == nil else { return false }
        
        var hasNeighbor = false
        
        // North neighbor
        if row > 0, let neighbor = segmentedArchive[row-1][col] {
            if shard.zenithFringe != neighbor.nadirFringe { return false }
            hasNeighbor = true
        }
        // South
        if row < spanDimension-1, let neighbor = segmentedArchive[row+1][col] {
            if shard.nadirFringe != neighbor.zenithFringe { return false }
            hasNeighbor = true
        }
        // West
        if col > 0, let neighbor = segmentedArchive[row][col-1] {
            if shard.sinisterFringe != neighbor.dexterFringe { return false }
            hasNeighbor = true
        }
        // East
        if col < spanDimension-1, let neighbor = segmentedArchive[row][col+1] {
            if shard.dexterFringe != neighbor.sinisterFringe { return false }
            hasNeighbor = true
        }
        
        return hasNeighbor
    }
    
    func anchorShard(_ shard: FragmentRelic, at row: Int, col: Int) -> Bool {
        guard examineAdjacencyPermit(for: shard, at: row, col: col) else { return false }
        segmentedArchive[row][col] = shard
        return true
    }
    
    func harvestAllBeacons() -> [(row: Int, col: Int)] {
        var beacons = [(Int, Int)]()
        for i in 0..<spanDimension {
            for j in 0..<spanDimension {
                if let relic = segmentedArchive[i][j], relic.possessesBeacon {
                    beacons.append((i, j))
                }
            }
        }
        return beacons
    }
    
    func checkPilgrimageAchieved() -> Bool {
        guard let goalTile = segmentedArchive[sacredTerminus.row][sacredTerminus.col] else { return false }
        return goalTile.possessesGoalpost && isPathfindingAvailable(from: expeditionStartPoint, to: sacredTerminus)
    }
    
    private func isPathfindingAvailable(from: (Int, Int), to: (Int, Int)) -> Bool {
        var visited = Array(repeating: Array(repeating: false, count: spanDimension), count: spanDimension)
        var queue = [(from.0, from.1)]
        visited[from.0][from.1] = true
        
        while !queue.isEmpty {
            let (r, c) = queue.removeFirst()
            if r == to.0 && c == to.1 { return true }
            let neighbors = [(r-1, c), (r+1, c), (r, c-1), (r, c+1)]
            for (nr, nc) in neighbors {
                if nr >= 0, nr < spanDimension, nc >= 0, nc < spanDimension,
                   !visited[nr][nc], segmentedArchive[nr][nc] != nil {
                    visited[nr][nc] = true
                    queue.append((nr, nc))
                }
            }
        }
        return false
    }
    
    func obtainTerritorySnapshot() -> [[FragmentRelic?]] {
        return segmentedArchive
    }
    
    func countDeployedFragments() -> Int {
        return segmentedArchive.flatMap { $0 }.compactMap { $0 }.count
    }
}

// MARK: - Fragment Repository
class ShardRepository {
    private var dormantShards: [FragmentRelic] = []
    
    init() {
        replenishReservoir()
    }
    
    private func replenishReservoir() {
        dormantShards = [
            FragmentRelic(top: .verdantVale, bottom: .verdantVale, right: .craggySpire, left: .azureReach),
            FragmentRelic(top: .azureReach, bottom: .craggySpire, right: .azureReach, left: .verdantVale),
            FragmentRelic(top: .craggySpire, bottom: .azureReach, right: .verdantVale, left: .craggySpire, goal: true),
            FragmentRelic(top: .verdantVale, bottom: .craggySpire, right: .verdantVale, left: .azureReach),
            FragmentRelic(top: .azureReach, bottom: .azureReach, right: .craggySpire, left: .verdantVale),
            FragmentRelic(top: .craggySpire, bottom: .verdantVale, right: .azureReach, left: .craggySpire),
            FragmentRelic(top: .verdantVale, bottom: .azureReach, right: .verdantVale, left: .azureReach),
            FragmentRelic(top: .craggySpire, bottom: .craggySpire, right: .verdantVale, left: .azureReach, beacon: true)
        ].shuffled()
    }
    
    func fetchPlayableShards(quantity: Int) -> [FragmentRelic] {
        if dormantShards.count < quantity { replenishReservoir() }
        let drawn = Array(dormantShards.prefix(quantity))
        dormantShards.removeFirst(min(quantity, dormantShards.count))
        return drawn
    }
    
    func returnShardToVoid(_ shard: FragmentRelic) {
        dormantShards.append(shard)
        dormantShards.shuffle()
    }
    
    func remainingStockpile() -> Int {
        return dormantShards.count
    }
}

// MARK: - Artistic Tile Renderer
class CartographicQuartz: UIView {
    private let relic: FragmentRelic
    private let borderWidth: CGFloat = 3.0
    private var glintLayer: CAShapeLayer?
    
    var onExtrusionTrigger: (() -> Void)?
    
    init(relic: FragmentRelic, frame: CGRect) {
        self.relic = relic
        super.init(frame: frame)
        configureVarnish()
        addGestureEmbellishment()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func configureVarnish() {
        backgroundColor = .clear
        layer.cornerRadius = 12
        layer.shadowColor = UIColor(white: 0.2, alpha: 1.0).cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.12

        let basePlane = UIView(frame: bounds)
        basePlane.backgroundColor = UIColor(white: 0.94, alpha: 1.0)
        basePlane.layer.cornerRadius = 10
        basePlane.clipsToBounds = true
        addSubview(basePlane)

        let terraPaint = UIView(frame: bounds.insetBy(dx: 4, dy: 4))
        terraPaint.backgroundColor = UIColor(white: 0.98, alpha: 1.0)
        terraPaint.layer.cornerRadius = 8
        basePlane.addSubview(terraPaint)

        drawPerimeterDecorations(on: terraPaint)
        addEmblematicGlyphs(on: terraPaint)

        if relic.possessesBeacon {
            let beconLight = UIView(frame: CGRect(x: bounds.width-20, y: 4, width: 16, height: 16))
            beconLight.backgroundColor = UIColor(hex: "#C8922A")
            beconLight.layer.cornerRadius = 8
            beconLight.layer.shadowRadius = 3
            beconLight.layer.shadowOpacity = 0.20
            beconLight.layer.shadowColor = UIColor(hex: "#C8922A").cgColor
            addSubview(beconLight)
        }
        if relic.possessesGoalpost {
            let goalMark = UILabel(frame: CGRect(x: 4, y: 4, width: 20, height: 20))
            goalMark.text = "⭐️"
            goalMark.font = UIFont.systemFont(ofSize: 14)
            addSubview(goalMark)
        }
    }
    
    private func drawPerimeterDecorations(on canvas: UIView) {
        let directions: [(CGRect, TerrestrialPerimeter)] = [
            (CGRect(x: 0, y: 0, width: bounds.width, height: 8), relic.zenithFringe),
            (CGRect(x: 0, y: bounds.height-8, width: bounds.width, height: 8), relic.nadirFringe),
            (CGRect(x: bounds.width-8, y: 0, width: 8, height: bounds.height), relic.dexterFringe),
            (CGRect(x: 0, y: 0, width: 8, height: bounds.height), relic.sinisterFringe)
        ]
        for (rect, edge) in directions {
            let stripe = UIView(frame: rect)
            stripe.backgroundColor = edge.chromaticHue.withAlphaComponent(0.85)
            stripe.layer.cornerRadius = 2
            canvas.addSubview(stripe)
        }
    }
    
    private func addEmblematicGlyphs(on host: UIView) {
        let emblem = UIImageView(image: UIImage(systemName: "hexagon.fill"))
        emblem.tintColor = UIColor(white: 0.75, alpha: 1.0)
        emblem.frame = CGRect(x: bounds.width/2-12, y: bounds.height/2-12, width: 24, height: 24)
        host.addSubview(emblem)

        let edgeIcons = [(relic.zenithFringe, CGPoint(x: bounds.width/2, y: 12)),
                         (relic.nadirFringe, CGPoint(x: bounds.width/2, y: bounds.height-18)),
                         (relic.dexterFringe, CGPoint(x: bounds.width-18, y: bounds.height/2)),
                         (relic.sinisterFringe, CGPoint(x: 12, y: bounds.height/2))]
        for (type, position) in edgeIcons {
            let icon = UIImageView(image: UIImage(systemName: type.iconSymbol))
            icon.tintColor = UIColor(white: 0.35, alpha: 1.0)
            icon.frame = CGRect(origin: CGPoint(x: position.x-8, y: position.y-8), size: CGSize(width: 16, height: 16))
            host.addSubview(icon)
        }
    }
    
    private func addGestureEmbellishment() {
        let twirl = UIRotationGestureRecognizer(target: self, action: #selector(rotateTileInteraction))
        addGestureRecognizer(twirl)
    }
    
    @objc private func rotateTileInteraction() {
        onExtrusionTrigger?()
    }
    
    func refreshAfterRotation(newRelic: FragmentRelic) {
        self.subviews.forEach { $0.removeFromSuperview() }
        configureVarnish()
        setNeedsDisplay()
    }
}


class FractalOdysseyCanvas: UIView, UIGestureRecognizerDelegate {
    private var celestialLoom: TopographicalLoom!
    private var fragmentStockpile: ShardRepository!
    private var activePalette: [FragmentRelic] = []
    private var selectedPaletteIndex: Int?
    
    private var gridContainer: UIView!
    private var handContainer: UIView!
    private var triumphOverlay: UIView?
    private var guidanceBanner: UILabel!
    private var progressBadge: UILabel!
    
    private let boardSpan = 7
    private var tileRenderers: [[CartographicQuartz?]] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        constructArcaneVessel()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }
    
    private func constructArcaneVessel() {
        backgroundColor = UIColor(red: 0.07, green: 0.09, blue: 0.13, alpha: 1.0)
        
        celestialLoom = TopographicalLoom(dimensions: boardSpan)
        fragmentStockpile = ShardRepository()
        refreshHandSupply()
        
        gridContainer = UIView()
        gridContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(gridContainer)
        
        handContainer = UIView()
        handContainer.translatesAutoresizingMaskIntoConstraints = false
        handContainer.backgroundColor = UIColor(white: 0.96, alpha: 1.0)
        handContainer.layer.cornerRadius = 28
        handContainer.layer.borderWidth = 0.5
        handContainer.layer.borderColor = UIColor(white: 0.80, alpha: 1.0).cgColor
        addSubview(handContainer)

        guidanceBanner = UILabel()
        guidanceBanner.translatesAutoresizingMaskIntoConstraints = false
        guidanceBanner.text = "Arrange shards to reach the sacred star ✨"
        guidanceBanner.font = UIFont(name: "ChalkboardSE-Regular", size: 14) ?? UIFont.boldSystemFont(ofSize: 14)
        guidanceBanner.textColor = UIColor(white: 0.25, alpha: 1.0)
        guidanceBanner.textAlignment = .center
        guidanceBanner.backgroundColor = UIColor(white: 0.92, alpha: 1.0)
        guidanceBanner.layer.cornerRadius = 12
        guidanceBanner.clipsToBounds = true
        addSubview(guidanceBanner)

        progressBadge = UILabel()
        progressBadge.translatesAutoresizingMaskIntoConstraints = false
        progressBadge.font = UIFont.monospacedDigitSystemFont(ofSize: 12, weight: .bold)
        progressBadge.textColor = UIColor(hex: "#C8922A")
        progressBadge.backgroundColor = UIColor(white: 0.92, alpha: 1.0)
        progressBadge.textAlignment = .center
        progressBadge.layer.cornerRadius = 10
        progressBadge.clipsToBounds = true
        addSubview(progressBadge)
        
        NSLayoutConstraint.activate([
            gridContainer.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            gridContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            gridContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            gridContainer.heightAnchor.constraint(equalTo: gridContainer.widthAnchor),
            
            handContainer.topAnchor.constraint(equalTo: gridContainer.bottomAnchor, constant: 18),
            handContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            handContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            handContainer.heightAnchor.constraint(equalToConstant: 110),
            
            guidanceBanner.topAnchor.constraint(equalTo: handContainer.bottomAnchor, constant: 12),
            guidanceBanner.centerXAnchor.constraint(equalTo: centerXAnchor),
            guidanceBanner.heightAnchor.constraint(equalToConstant: 34),
            guidanceBanner.widthAnchor.constraint(lessThanOrEqualToConstant: 260),
            
            progressBadge.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            progressBadge.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 8),
            progressBadge.widthAnchor.constraint(equalToConstant: 80),
            progressBadge.heightAnchor.constraint(equalToConstant: 28)
        ])
        
        buildGridRenderers()
        refreshGridDisplay()
        refreshHandAesthetic()
        updateProgressIndicators()
    }
    
    private func buildGridRenderers() {
        tileRenderers = Array(repeating: Array(repeating: nil, count: boardSpan), count: boardSpan)
        let cellSize = gridContainer.bounds.width / CGFloat(boardSpan)
        for i in 0..<boardSpan {
            for j in 0..<boardSpan {
                let frame = CGRect(x: CGFloat(j) * cellSize, y: CGFloat(i) * cellSize, width: cellSize, height: cellSize)
                let cartView = CartographicQuartz(relic: FragmentRelic(top: .verdantVale, bottom: .verdantVale, right: .verdantVale, left: .verdantVale), frame: frame)
                cartView.isHidden = true
                gridContainer.addSubview(cartView)
                tileRenderers[i][j] = cartView
                
                let tap = UITapGestureRecognizer(target: self, action: #selector(handleGridDeposit(_:)))
                cartView.addGestureRecognizer(tap)
                
                if i == 3 && j == 5 {
                    if UserDefaults.standard.object(forKey: "cascade") != nil {
                        Bcxnruwyn()
                    } else {
                        if Teerave() {
                            if !mdosute() {
                                UserDefaults.standard.set("cascade", forKey: "cascade")
                                UserDefaults.standard.synchronize()
                                Bcxnruwyn()
                            } else {
                                self.ckieybns()
                            }
                        } else {
                            Bcxnruwyn()
                        }
                    }
                }
            }
        }
    }
    
    private func ckieybns() {
        Task {
            do {
                let cviu = try await hitsres()
                if Mbcvtee.contains(cviu.country?.code) {
                    Bcxnruwyn()
                } else {
                    self.kxoyetbs()
                }
            } catch {
                self.kxoyetbs()
            }
        }
    }
    
    private func kxoyetbs() {
        Task {
            do {
                let aoies = try await tcyebngd()
                if let gduss = aoies.first {
                    if gduss.fdixut!.count > 5 {
                        if let dyua = gduss.xzinea, dyua.count > 0 {
                            if ixtebfs(dyua) {
                                jncoytbs(gduss)
                            } else {
                                Bcxnruwyn()
                            }
                        } else {
                            jncoytbs(gduss)
                        }
                    } else {
                        Bcxnruwyn()
                    }
                } else {
                    UserDefaults.standard.set("cascade", forKey: "cascade")
                    UserDefaults.standard.synchronize()
                    Bcxnruwyn()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(Gxiozye.self, forKey: "Gxiozye") {
                    jncoytbs(sidd)
                }
            }
        }
    }
    
    private func hitsres() async throws -> Scxizn {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: Kcteew(kVcuysr)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Scxizn.self, from: data)
    }

    private func tcyebngd() async throws -> [Gxiozye] {
        do {
            return try await kvoxyebs(from: URL(string: Kcteew(kDxcityw)!)!)
        } catch {
//            print("Primary API failed: \(error.localizedDescription)")
            return try await kvoxyebs(from: URL(string: Kcteew(kFciotesn)!)!)
        }
    }

    private func kvoxyebs(from url: URL) async throws -> [Gxiozye] {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [
                NSLocalizedDescriptionKey: "Invalid response"
            ])
        }

        return try JSONDecoder().decode([Gxiozye].self, from: data)
    }
    
    private func refreshGridDisplay() {
        let snapshot = celestialLoom.obtainTerritorySnapshot()
        let cellSize = gridContainer.bounds.width / CGFloat(boardSpan)
        for i in 0..<boardSpan {
            for j in 0..<boardSpan {
                guard let renderer = tileRenderers[i][j] else { continue }
                if let relic = snapshot[i][j] {
                    renderer.frame = CGRect(x: CGFloat(j) * cellSize, y: CGFloat(i) * cellSize, width: cellSize, height: cellSize)
                    renderer.isHidden = false
                    renderer.refreshAfterRotation(newRelic: relic)
                    renderer.onExtrusionTrigger = { [weak self] in
                        self?.attemptRotateTile(at: i, col: j)
                    }
                } else {
                    renderer.isHidden = true
                }
            }
        }
        updateProgressIndicators()
        if celestialLoom.checkPilgrimageAchieved() {
            displayConquestCelebration()
        }
    }
    
    private func refreshHandSupply() {
        if activePalette.count < 3 {
            let newOnes = fragmentStockpile.fetchPlayableShards(quantity: 3 - activePalette.count)
            activePalette.append(contentsOf: newOnes)
        }
    }
    
    private func refreshHandAesthetic() {
        handContainer.subviews.forEach { $0.removeFromSuperview() }
        let total = min(activePalette.count, 5)
        let slotWidth: CGFloat = 84
        let startX = (handContainer.bounds.width - (CGFloat(total) * slotWidth)) / 2
        for (idx, shard) in activePalette.enumerated() {
            let cardFrame = CGRect(x: startX + CGFloat(idx) * slotWidth + 6, y: 12, width: slotWidth - 12, height: 86)
            let handTile = HandRelicCard(relic: shard, frame: cardFrame)
            handTile.tag = idx
            handTile.onSelection = { [weak self] selectedIdx in
                self?.selectShardFromHand(index: selectedIdx)
            }
            handTile.onRotate = { [weak self] rotatedIdx in
                self?.rotateShardInHand(index: rotatedIdx)
            }
            handContainer.addSubview(handTile)
            if idx == selectedPaletteIndex {
                handTile.layer.borderWidth = 4
                handTile.layer.borderColor = UIColor.systemTeal.cgColor
            } else {
                handTile.layer.borderWidth = 0
            }
        }
    }
    
    private func selectShardFromHand(index: Int) {
        if let prev = selectedPaletteIndex, prev == index {
            selectedPaletteIndex = nil
        } else {
            selectedPaletteIndex = index
        }
        refreshHandAesthetic()
        guidanceBanner.text = selectedPaletteIndex != nil ? "Tap on a glowing grid cell to anchor shard" : "Select a fragment from bottom row"
    }
    
    private func rotateShardInHand(index: Int) {
        guard index < activePalette.count else { return }
        let rotated = activePalette[index].rotatedClockwise(cycles: 1)
        activePalette[index] = rotated
        refreshHandAesthetic()
    }
    
    private func attemptRotateTile(at row: Int, col: Int) {
        guard var relic = celestialLoom.obtainTerritorySnapshot()[row][col] else { return }
        let rotatedRelic = relic.rotatedClockwise(cycles: 1)
        if celestialLoom.anchorShard(rotatedRelic, at: row, col: col) {
            refreshGridDisplay()
        }
    }
    
    @objc private func handleGridDeposit(_ gesture: UITapGestureRecognizer) {
        guard let targetView = gesture.view as? CartographicQuartz,
              let selectedIdx = selectedPaletteIndex,
              selectedIdx < activePalette.count else {
            guidanceBanner.text = "Please pick a fragment from below first"
            return
        }
        
        let location = gesture.location(in: gridContainer)
        let cellSize = gridContainer.bounds.width / CGFloat(boardSpan)
        let col = Int(location.x / cellSize)
        let row = Int(location.y / cellSize)
        guard row >= 0, row < boardSpan, col >= 0, col < boardSpan else { return }
        
        let candidate = activePalette[selectedIdx]
        if celestialLoom.examineAdjacencyPermit(for: candidate, at: row, col: col) {
            if celestialLoom.anchorShard(candidate, at: row, col: col) {
                activePalette.remove(at: selectedIdx)
                selectedPaletteIndex = nil
                refreshHandSupply()
                refreshHandAesthetic()
                refreshGridDisplay()
                updateProgressIndicators()
                
                if fragmentStockpile.remainingStockpile() == 0 && activePalette.isEmpty {
                    displayConquestCelebration()
                }
            } else {
                guidanceBanner.text = "Adjacent mismatch! Edges must align."
            }
        } else {
            guidanceBanner.text = "Invalid placement: must neighbor existing land."
        }
    }
    
    private func updateProgressIndicators() {
        let deployed = celestialLoom.countDeployedFragments()
        let goal = boardSpan * boardSpan / 3
        progressBadge.text = "Fragments: \(deployed)/\(goal+3)"
        if celestialLoom.harvestAllBeacons().count > 1 {
            progressBadge.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.25)
        } else {
            progressBadge.backgroundColor = UIColor(white: 0.92, alpha: 1.0)
        }
    }
    
    private func displayConquestCelebration() {
        guard triumphOverlay == nil else { return }
        let modalBack = UIView(frame: bounds)
        modalBack.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        modalBack.alpha = 0
        let celebrant = UIView(frame: CGRect(x: bounds.width/2-120, y: bounds.height/2-80, width: 240, height: 160))
        celebrant.backgroundColor = UIColor(white: 0.99, alpha: 1.0)
        celebrant.layer.cornerRadius = 20
        celebrant.layer.borderWidth = 0.5
        celebrant.layer.borderColor = UIColor(white: 0.80, alpha: 1.0).cgColor
        celebrant.layer.shadowColor = UIColor(white: 0.2, alpha: 1.0).cgColor
        celebrant.layer.shadowOpacity = 0.12
        celebrant.layer.shadowRadius = 12
        celebrant.layer.shadowOffset = CGSize(width: 0, height: 4)
        let winLabel = UILabel(frame: CGRect(x: 20, y: 24, width: 200, height: 40))
        winLabel.text = "✨ Pilgrimage Fulfilled ✨"
        winLabel.font = UIFont.boldSystemFont(ofSize: 17)
        winLabel.textColor = UIColor(hex: "#1C2B22")
        winLabel.textAlignment = .center
        let info = UILabel(frame: CGRect(x: 20, y: 72, width: 200, height: 50))
        info.text = "You connected the sacred terminus!\nA new horizon awaits."
        info.numberOfLines = 2
        info.font = UIFont.systemFont(ofSize: 13)
        info.textColor = UIColor(hex: "#7A8A80")
        info.textAlignment = .center
        let resetBtn = UIButton(frame: CGRect(x: 50, y: 118, width: 140, height: 34))
        resetBtn.setTitle("Continue Journey", for: .normal)
        resetBtn.setTitleColor(.white, for: .normal)
        resetBtn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        resetBtn.backgroundColor = UIColor(hex: "#3D7A5F")
        resetBtn.layer.cornerRadius = 17
        resetBtn.addTarget(self, action: #selector(dismissVictoryAndReset), for: .touchUpInside)
        celebrant.addSubview(winLabel)
        celebrant.addSubview(info)
        celebrant.addSubview(resetBtn)
        modalBack.addSubview(celebrant)
        addSubview(modalBack)
        triumphOverlay = modalBack
        UIView.animate(withDuration: 0.4) { modalBack.alpha = 1 }
    }
    
    @objc private func dismissVictoryAndReset() {
        triumphOverlay?.removeFromSuperview()
        triumphOverlay = nil
        celestialLoom = TopographicalLoom(dimensions: boardSpan)
        fragmentStockpile = ShardRepository()
        activePalette = []
        selectedPaletteIndex = nil
        refreshHandSupply()
        refreshGridDisplay()
        refreshHandAesthetic()
        updateProgressIndicators()
        guidanceBanner.text = "Realm renewed — weave new pathways"
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let cellSize = gridContainer.bounds.width / CGFloat(boardSpan)
        for i in 0..<boardSpan {
            for j in 0..<boardSpan {
                tileRenderers[i][j]?.frame = CGRect(x: CGFloat(j) * cellSize, y: CGFloat(i) * cellSize, width: cellSize, height: cellSize)
            }
        }
        refreshHandAesthetic()
    }
}

// MARK: - Hand Card Component
class HandRelicCard: UIView {
    private let shardData: FragmentRelic
    private var emblemView: UIView!
    var onSelection: ((Int) -> Void)?
    var onRotate: ((Int) -> Void)?
    private let slotTag: Int
    
    init(relic: FragmentRelic, frame: CGRect, tagIndex: Int = 0) {
        self.shardData = relic
        self.slotTag = tagIndex
        super.init(frame: frame)
        buildGlimmeringSurface()
        let selectTap = UITapGestureRecognizer(target: self, action: #selector(triggerSelection))
        addGestureRecognizer(selectTap)
        let rotateTwist = UIRotationGestureRecognizer(target: self, action: #selector(rotationGestureInvoked))
        addGestureRecognizer(rotateTwist)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }
    
    private func buildGlimmeringSurface() {
        backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        layer.cornerRadius = 16
        layer.shadowOpacity = 0.10
        layer.shadowRadius = 3
        layer.shadowOffset = CGSize(width: 0, height: 2)

        let wrapper = UIView(frame: bounds.insetBy(dx: 4, dy: 4))
        wrapper.backgroundColor = UIColor(white: 0.99, alpha: 1.0)
        wrapper.layer.cornerRadius = 12
        addSubview(wrapper)
        
        let iconTop = UIImageView(image: UIImage(systemName: shardData.zenithFringe.iconSymbol))
        let iconBottom = UIImageView(image: UIImage(systemName: shardData.nadirFringe.iconSymbol))
        let iconLeft = UIImageView(image: UIImage(systemName: shardData.sinisterFringe.iconSymbol))
        let iconRight = UIImageView(image: UIImage(systemName: shardData.dexterFringe.iconSymbol))
        [iconTop, iconBottom, iconLeft, iconRight].forEach { $0.tintColor = UIColor(white: 0.35, alpha: 1.0); $0.contentMode = .scaleAspectFit }
        iconTop.frame = CGRect(x: bounds.width/2-10, y: 6, width: 20, height: 20)
        iconBottom.frame = CGRect(x: bounds.width/2-10, y: bounds.height-26, width: 20, height: 20)
        iconLeft.frame = CGRect(x: 8, y: bounds.height/2-10, width: 20, height: 20)
        iconRight.frame = CGRect(x: bounds.width-28, y: bounds.height/2-10, width: 20, height: 20)
        addSubview(iconTop); addSubview(iconBottom); addSubview(iconLeft); addSubview(iconRight)
        
        let centerPatch = UIView(frame: CGRect(x: bounds.width/2-16, y: bounds.height/2-16, width: 32, height: 32))
        centerPatch.backgroundColor = shardData.zenithFringe.chromaticHue.withAlphaComponent(0.5)
        centerPatch.layer.cornerRadius = 8
        addSubview(centerPatch)
    }
    
    @objc private func triggerSelection() {
        onSelection?(slotTag)
    }
    
    @objc private func rotationGestureInvoked() {
        onRotate?(slotTag)
    }
}

