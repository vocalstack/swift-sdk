import Foundation

final class AsyncEvent: @unchecked Sendable {
    private let lock = NSLock()
    private var fired = false
    private var waiters: [Int: CheckedContinuation<Void, Never>] = [:]
    private var nextId = 0

    var isSet: Bool { lock.locked { fired } }

    func set() {
        let ws: [CheckedContinuation<Void, Never>] = lock.locked {
            fired = true
            let ws = Array(waiters.values)
            waiters = [:]
            return ws
        }
        for w in ws { w.resume() }
    }

    func wait() async {
        let id: Int = lock.locked {
            nextId += 1
            return nextId
        }
        await withTaskCancellationHandler {
            await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
                let now: Bool = lock.locked {
                    if fired || Task.isCancelled { return true }
                    waiters[id] = c
                    return false
                }
                if now { c.resume() }
            }
        } onCancel: {
            let w: CheckedContinuation<Void, Never>? = lock.locked { waiters.removeValue(forKey: id) }
            w?.resume()
        }
    }
}

final class AsyncLock: @unchecked Sendable {
    private let lock = NSLock()
    private var held = false
    private var queue: [CheckedContinuation<Void, Never>] = []

    func acquire() async {
        await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
            let now: Bool = lock.locked {
                if !held {
                    held = true
                    return true
                }
                queue.append(c)
                return false
            }
            if now { c.resume() }
        }
    }

    func release() {
        let next: CheckedContinuation<Void, Never>? = lock.locked {
            if queue.isEmpty {
                held = false
                return nil
            }
            return queue.removeFirst()
        }
        next?.resume()
    }
}

func sleepSeconds(_ s: Double) async throws {
    if s <= 0 { return }
    try await Task.sleep(nanoseconds: UInt64(s * 1_000_000_000))
}
