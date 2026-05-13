import Foundation
import Network

final class NetworkReachabilityService: NetworkReachabilityMonitoring {

    static let shared = NetworkReachabilityService()

    private var monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "network.reachability.monitor", qos: .background)
    private let stateQueue = DispatchQueue(label: "network.reachability.state", qos: .utility)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        stateQueue.async {
            self.callback = callback
            guard !self.started else {
                DataLayerLogger.debug("NetworkReachabilityService start ignored: already started")
                return
            }
            self.started = true

            self.monitor.pathUpdateHandler = { [weak self] path in
                let isConnected = path.status == .satisfied
                DispatchQueue.main.async {
                    self?.callback?(isConnected)
                }
            }

            self.monitor.start(queue: self.queue)
        }
    }

    func stop() {
        stateQueue.async {
            guard self.started else { return }
            self.monitor.cancel()
            self.monitor = NWPathMonitor()
            self.started = false
            self.callback = nil
        }
    }
}
