import Foundation
import os

enum DataLayerLogger {
    private static let logger = Logger(subsystem: "com.cascading.app", category: "DataLayer")
    private static var isVerboseEnabled: Bool {
#if DEBUG
        return true
#else
        return false
#endif
    }

    static func debug(_ message: String) {
        guard isVerboseEnabled else { return }
        logger.debug("\(message, privacy: .public)")
    }

    static func warning(_ message: String) {
        guard isVerboseEnabled else { return }
        logger.warning("\(message, privacy: .public)")
    }

    static func info(_ message: String) {
        guard isVerboseEnabled else { return }
        logger.info("\(message, privacy: .public)")
    }

    static func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
    }
}
