//
//  SwiftPrimitives_GCD.swift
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

nonisolated final class CounterSerialQueue: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private let queue = DispatchQueue(label: "CounterSerialQueueAsync") // (attributes: .concurrent) wouldn't have done
    private var value = 0

    func increment(iterationIndex: Int) async -> Int {
        await withCheckedContinuation { continuation in
            queue.async {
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

nonisolated final class CounterConcurrentQueueBarrierFlag: SwiftPrimitiveConcurrencyTester, @unchecked Sendable {
    private let queue = DispatchQueue(label: "CounterConcurrentQueueBarrierFlag", attributes: .concurrent)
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
