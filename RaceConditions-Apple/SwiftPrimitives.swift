//
//  SwiftPrimitives.swift
//  RaceConditions-Apple
//
//  Created by Anand Kumar on 12/10/26.
//

import Synchronization
import notify
import Darwin
import Combine
import Foundation
import os

enum SwiftPrimitive: String, CaseIterable {
    case plainClass
    case actor
    case gcdSerialQueue
    case gcdSerialQueueWithTaskAndCombine
    case gcdDispatchBarrier
    case gcdDispatchSemaphore
    case nsLock
    case osAllocatedUnfairLock
    case mutex
    case atomic
}

nonisolated protocol SwiftPrimitiveConcurrencyTester: Sendable {
    func increment(iterationIndex: Int) async -> Int
    func getValue() async -> Int
}

nonisolated final class CounterClass: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private(set) var value = 0

    func increment(iterationIndex: Int) -> Int {
        value = value + 1
        return value
    }

    func getValue() -> Int {
        value
    }
}

actor CounterActor: SwiftPrimitiveConcurrencyTester {
    var value = 0

    func increment(iterationIndex: Int) -> Int {
        value = value + 1
        return value
    }

    func getValue() -> Int {
        value
    }
}

nonisolated final class CounterSerialQueue: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private let queue = DispatchQueue(label: "CounterSerialQueue")
    private var value = 0

    func increment(iterationIndex: Int) -> Int {
        queue.sync {
            value += 1
            return value
        }
    }

    func getValue() -> Int {
        queue.sync { value }
    }
}

nonisolated final class CounterSerialQueueWithTaskAndCombine: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private let queue = DispatchQueue(label: "CounterGCDWithCombine")
    private var value = 0

    func increment(iterationIndex: Int) async -> Int {
        await perform {
            self.value += 1
            return self.value
        }
    }

    func getValue() async -> Int {
        await perform { self.value }
    }

    private func perform(_ operation: @escaping @Sendable () -> Int) async -> Int {
        await Task {
            let results = Just(())
                .receive(on: queue)
                .map { operation() }
                .values

            for await result in results {
                return result
            }
            preconditionFailure("Just must publish one result")
        }.value
    }
}

nonisolated final class CounterDispatchBarrier: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private let queue = DispatchQueue(label: "CounterDispatchBarrier", attributes: .concurrent)
    private var value = 0

    func increment(iterationIndex: Int) async -> Int {
        await withCheckedContinuation { continuation in
            queue.async(flags: .barrier) {
                self.value += 1
                continuation.resume(returning: self.value)
            }
        }
    }

    func getValue() async -> Int {
        await withCheckedContinuation { continuation in
            queue.async {
                continuation.resume(returning: self.value)
            }
        }
    }
}

nonisolated final class CounterDispatchSemaphore: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private let semaphore = DispatchSemaphore(value: 1)
    private var value = 0

    func increment(iterationIndex: Int) -> Int {
        semaphore.wait()
        defer { semaphore.signal() }

        value += 1
        return value
    }

    func getValue() -> Int {
        semaphore.wait()
        defer { semaphore.signal() }

        return value
    }
}

nonisolated final class CounterNSLock: @unchecked Sendable, SwiftPrimitiveConcurrencyTester {
    private var value = 0
    private let lock = NSLock()

    func increment(iterationIndex: Int) -> Int {
        lock.lock()
        value += 1
        let incrementedValue = value
        lock.unlock()
        
        return incrementedValue
    }
    
    func getValue() -> Int {
        lock.lock()
        defer { lock.unlock() }

        return value
    }
}

nonisolated final class CounterOSAllocatedUnfairLock: SwiftPrimitiveConcurrencyTester {
    private let lock = OSAllocatedUnfairLock(initialState: 0)

    func increment(iterationIndex: Int) -> Int {
        lock.withLock { value in
            value += 1
            return value
        }
    }

    func getValue() -> Int {
        lock.withLock { $0 }
    }
}

nonisolated final class CounterMutex: SwiftPrimitiveConcurrencyTester {
    
    private let mutexLock = Mutex(0)

    func increment(iterationIndex: Int) -> Int {
        mutexLock.withLock { value in
            value += 1
            return value
        }
    }

    func getValue() -> Int {
        mutexLock.withLock { $0 }
    }
}

nonisolated final class CounterAtomic: SwiftPrimitiveConcurrencyTester {
    private let counter = Atomic<Int>(0)

    func increment(iterationIndex: Int) -> Int {
        counter.wrappingAdd(1, ordering: .relaxed).newValue
    }

    func getValue() -> Int {
        counter.load(ordering: .relaxed)
    }
}
