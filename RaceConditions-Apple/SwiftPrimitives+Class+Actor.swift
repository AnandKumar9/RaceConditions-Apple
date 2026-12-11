//
//  ClassAndActor.swift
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
