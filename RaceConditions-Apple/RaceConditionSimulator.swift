//
//  RaceConditionSimulator.swift
//  RaceConditions-Apple
//
//  Created by Anand Kumar on 12/10/26.
//

import Foundation

func simulatePossibleRaceCondition(_ primitive: SwiftPrimitive) async -> String {
    switch primitive {
    case .plainClass:
        return await simulatePossibleRaceCondition(using: CounterClass())
    case .actor:
        return await simulatePossibleRaceCondition(using: CounterActor())
    case .gcdSerialQueue:
        return await simulatePossibleRaceCondition(using: CounterSerialQueue())
    case .gcdSerialQueueWithTaskAndCombine:
        return await simulatePossibleRaceCondition(using: CounterSerialQueueWithTaskAndCombine())
    case .gcdDispatchBarrier:
        return await simulatePossibleRaceCondition(using: CounterDispatchBarrier())
    case .gcdDispatchSemaphore:
        return await simulatePossibleRaceCondition(using: CounterDispatchSemaphore())
    case .nsLock:
        return await simulatePossibleRaceCondition(using: CounterNSLock())
    case .osAllocatedUnfairLock:
        return await simulatePossibleRaceCondition(using: CounterOSAllocatedUnfairLock())
    case .mutex:
        return await simulatePossibleRaceCondition(using: CounterMutex())
    case .atomic:
        return await simulatePossibleRaceCondition(using: CounterAtomic())
    }
}

private func simulatePossibleRaceCondition(using counter: SwiftPrimitiveConcurrencyTester) async -> String {
    let numberOfIterations = 100_000

    await withTaskGroup(of: Void.self) { group in
        for iteration in 1...numberOfIterations {
            group.addTask {
                _ = await counter.increment(iterationIndex: iteration)
            }
        }
    }

    let finalValue = await counter.getValue()
    let outcome = (finalValue == numberOfIterations) ? "No race condition" : "Race condition"
    
    return "\(outcome) (\(finalValue) / \(numberOfIterations))"
}
