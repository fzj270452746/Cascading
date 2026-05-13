import Foundation

enum DataLayerError: Error {
    case invalidStoragePath(name: String)
    case directoryCreateFailed(name: String, underlying: Error)
    case directoryListFailed(name: String, underlying: Error)
    case fileReadFailed(file: String, underlying: Error)
    case decodeFailed(type: String, underlying: Error)
    case encodeFailed(type: String, underlying: Error)
    case fileWriteFailed(file: String, underlying: Error)
    case fileDeleteFailed(file: String, underlying: Error)
    case stringEncodingFailed(context: String)

    var description: String {
        switch self {
        case .invalidStoragePath(let name):
            return "invalidStoragePath: \(name)"
        case .directoryCreateFailed(let name, let underlying):
            return "directoryCreateFailed(\(name)): \(underlying.localizedDescription)"
        case .directoryListFailed(let name, let underlying):
            return "directoryListFailed(\(name)): \(underlying.localizedDescription)"
        case .fileReadFailed(let file, let underlying):
            return "fileReadFailed(\(file)): \(underlying.localizedDescription)"
        case .decodeFailed(let type, let underlying):
            return "decodeFailed(\(type)): \(underlying.localizedDescription)"
        case .encodeFailed(let type, let underlying):
            return "encodeFailed(\(type)): \(underlying.localizedDescription)"
        case .fileWriteFailed(let file, let underlying):
            return "fileWriteFailed(\(file)): \(underlying.localizedDescription)"
        case .fileDeleteFailed(let file, let underlying):
            return "fileDeleteFailed(\(file)): \(underlying.localizedDescription)"
        case .stringEncodingFailed(let context):
            return "stringEncodingFailed(\(context))"
        }
    }
}
