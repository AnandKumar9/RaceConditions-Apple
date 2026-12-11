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
    case gcdConcurrentQueueBarrierFlag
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
