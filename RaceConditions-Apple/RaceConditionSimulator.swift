//
//  RaceConditionSimulator.swift
//  RaceConditions-Apple
//
//  Created by Anand Kumar on 12/10/26.
//

import Foundation

func simulatePossibleRaceCondition(_ primitive: SwiftPrimitive) async -> String {
    let counter = CounterClass()
    
    let numberOfIterations = 100_000

    await withTaskGroup(of: Void.self) { group in
        for iteration in 1...numberOfIterations {
            group.addTask {
                _ = counter.increment(iterationIndex: iteration)
            }
        }
    }

    let outcome = (counter.value == numberOfIterations) ? "No race condition" : "Race condition"
    return "\(outcome) (\(counter.value) / \(numberOfIterations))"
}

func simulatePossibleRaceCondition_actor(_ primitive: SwiftPrimitive) async -> String {
    let counter = CounterActor()
    
    let numberOfIterations = 100_000

    await withTaskGroup(of: Void.self) { group in
        for iteration in 1...numberOfIterations {
            group.addTask {
                _ = await counter.increment(iterationIndex: iteration)
            }
        }
    }

    let finalValue = await counter.value
    let outcome = (finalValue == numberOfIterations) ? "No race condition" : "Race condition"
    return "\(outcome) (\(finalValue) / \(numberOfIterations))"
}
