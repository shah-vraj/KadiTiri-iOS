import Foundation
import Network

final class NetworkHelper {

    // MARK: -
    // MARK: - Private variables

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.vraj.kaditiri.network", qos: .utility)
    private var latestPath: NWPath?

    // MARK: -
    // MARK: - Initializer

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.latestPath = path
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }

    // MARK: -
    // MARK: - Public functions

    func isNetworkAvailable() -> Bool {
        guard let path = latestPath else {
            return checkCurrentPath()
        }
        return path.status == .satisfied
    }

    // MARK: -
    // MARK: - Private functions

    private func checkCurrentPath() -> Bool {
        let semaphore = DispatchSemaphore(value: 0)
        let oneShot = NWPathMonitor()
        var result = false
        oneShot.pathUpdateHandler = { path in
            result = path.status == .satisfied
            semaphore.signal()
        }
        oneShot.start(queue: DispatchQueue(label: "com.vraj.kaditiri.network.oneshot"))
        semaphore.wait()
        oneShot.cancel()
        return result
    }
}
