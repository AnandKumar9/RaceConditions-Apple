//
//  SwiftPrimitives+Locks.swift
//  RaceConditions-Apple
//
//  Created by Anand Kumar on 12/11/26.
//

import Synchronization
import notify
import Darwin
import Combine
import Foundation
import os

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
        
/* OSAllocatedUnfairLock is Copyable. Both copies share the lock and its state. It will be easier to make a mistake such as this with a OSAllocatedUnfairLock, and cause recursive locking resulting in a trap. */
//        let copy = lock
//        return lock.withLock { _ in copy.withLock { $0 } }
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
        // Atomic is noncopyable. Uncommenting this would not compile.
//        let copy = counter
        return counter.load(ordering: .relaxed)
    }
}
