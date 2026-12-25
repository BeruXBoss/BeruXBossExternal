import Foundation
import CoreGraphics

struct MockTarget: Identifiable {
    let id: Int
    let name: String
    let distance: Int
    let bearing: Double
    let normalizedX: CGFloat
    let normalizedY: CGFloat
    let isAlly: Bool
}

enum MockWorld {
    static let targets: [MockTarget] = [
        .init(id: 1, name: "Target 01", distance: 24, bearing: 32, normalizedX: 0.25, normalizedY: 0.28, isAlly: false),
        .init(id: 2, name: "Target 02", distance: 48, bearing: 118, normalizedX: 0.72, normalizedY: 0.38, isAlly: false),
        .init(id: 3, name: "Ally 01", distance: 16, bearing: 245, normalizedX: 0.52, normalizedY: 0.68, isAlly: true),
        .init(id: 4, name: "Target 03", distance: 71, bearing: 301, normalizedX: 0.82, normalizedY: 0.75, isAlly: false)
    ]
}
