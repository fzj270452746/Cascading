//
//  AmplifierCurveGraph.swift
//  Cascading
//
//  Line chart showing multiplier progression across chain depth.
//

import UIKit

final class AmplifierCurveGraph: UIView {

    private var dataPoints: [(x: CGFloat, y: CGFloat)] = []
    private let curveLayer = CAShapeLayer()
    private let pointLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureGraph()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureGraph() {
        backgroundColor = .clear

        curveLayer.fillColor = UIColor.clear.cgColor
        curveLayer.strokeColor = ChromaSpectrum.electricCyan.cgColor
        curveLayer.lineWidth = 2.5
        curveLayer.lineCap = .round
        curveLayer.lineJoin = .round
        curveLayer.shadowColor = ChromaSpectrum.primaryText.cgColor
        curveLayer.shadowOpacity = 0.08
        curveLayer.shadowRadius = 3
        curveLayer.shadowOffset = CGSize(width: 0, height: 1)
        layer.addSublayer(curveLayer)

        pointLayer.fillColor = ChromaSpectrum.neonMagenta.cgColor
        layer.addSublayer(pointLayer)
    }

    func populate(amplificationPoints: [Int]) {
        guard !amplificationPoints.isEmpty else { return }
        let maxChain = max(CGFloat(amplificationPoints.count), 1)
        let maxValue = max(CGFloat(amplificationPoints.max() ?? 1), 1)

        dataPoints = amplificationPoints.enumerated().map { index, value in
            (x: CGFloat(index + 1) / maxChain, y: CGFloat(value) / maxValue)
        }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        renderCurve()
    }

    private func renderCurve() {
        guard !dataPoints.isEmpty, bounds.width > 0, bounds.height > 0 else { return }

        let inset: CGFloat = 20
        let graphWidth = bounds.width - inset * 2
        let graphHeight = bounds.height - inset * 2

        let mappedPoints = dataPoints.map { point in
            CGPoint(x: point.x * graphWidth + inset, y: (1 - point.y) * graphHeight + inset)
        }

        guard mappedPoints.count >= 2 else {
            renderSinglePoint(mappedPoints.first ?? .zero, inset: inset)
            return
        }

        let path = UIBezierPath()
        path.move(to: mappedPoints[0])

        for i in 1..<mappedPoints.count {
            let previous = mappedPoints[i - 1]
            let current = mappedPoints[i]
            let controlX = (previous.x + current.x) / 2
            path.addCurve(to: current, controlPoint1: CGPoint(x: controlX, y: previous.y),
                          controlPoint2: CGPoint(x: controlX, y: current.y))
        }

        curveLayer.path = path.cgPath

        // Draw data points
        let dotsPath = UIBezierPath()
        for point in mappedPoints {
            dotsPath.append(UIBezierPath(ovalIn: CGRect(x: point.x - 4, y: point.y - 4, width: 8, height: 8)))
        }
        pointLayer.path = dotsPath.cgPath
    }

    private func renderSinglePoint(_ point: CGPoint, inset: CGFloat) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: inset, y: point.y))
        path.addLine(to: CGPoint(x: bounds.width - inset, y: point.y))
        curveLayer.path = path.cgPath

        let dotsPath = UIBezierPath(ovalIn: CGRect(x: point.x - 4, y: point.y - 4, width: 8, height: 8))
        pointLayer.path = dotsPath.cgPath
    }
}
