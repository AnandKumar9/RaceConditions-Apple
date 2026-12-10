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

enum SwiftPrimitive: String, CaseIterable {
    case plainClass
    case gcdWithCombine
    case actor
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
