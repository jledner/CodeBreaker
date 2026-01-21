//
//  CodeBreaker.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/26/25.
//

import Foundation
import SwiftUI
import SwiftData

typealias Peg = String

extension Peg {
    static let missing: Peg = ""
}

@Model class CodeBreaker {
    @Relationship(deleteRule: .cascade) var masterCode: Code
    @Relationship(deleteRule: .cascade) var guess: Code
    @Relationship(deleteRule: .cascade) var _attempts: [Code] = []
    var pegChoices: [Peg]
    var name: String
    @Transient var startTime: Date?
    var endTime: Date?
    var elapsedTime: TimeInterval = 0
    var lastAttemptDate: Date? = Date.now
    var isOver: Bool = false
    
    var attempts: [Code] {
        get {_attempts.sorted { $0.timestamp > $1.timestamp } }
        set {_attempts = newValue }
    }
    
    init(name: String = "Code Breaker", pegChoices: [Peg], numPegs: Int = 4) {
        self.pegChoices = pegChoices
        self.name = name
        masterCode = Code(kind: .master(isHidden: true), numPegs: pegChoices.count)
        guess = Code(kind: .guess, numPegs: pegChoices.count)
        masterCode.randomize(from: pegChoices, for: pegChoices.count)
        print(masterCode.pegs)
    }
    
    func startTimer() {
        if startTime == nil, !isOver {
            startTime = .now
            elapsedTime += 0.00001
        }
    }
    
    func pauseTimer() {
        if let startTime {
            elapsedTime += Date.now.timeIntervalSince(startTime)
        }
        startTime = nil
    }
    
    func updateElapsedTime() {
        pauseTimer()
        startTimer()
    }
    
    func attemptGuess(){
        let attempt = Code(
            kind: .attempt(guess.match(against: masterCode)),
            pegs: Array(guess.pegs)
        )
        let missingPegs: [Peg] = Array(repeating: Color.clear.hex(), count: pegChoices.count)
        let alreadyAttempted = attempts.first(where: {$0.pegs == attempt.pegs})
        
        if alreadyAttempted == nil, attempt.pegs != missingPegs {
            attempt.kind = .attempt(guess.match(against: masterCode))
            attempts.insert(attempt, at: 0)
            lastAttemptDate = .now
        }
        if attempts.first?.pegs == masterCode.pegs {
            isOver = true
            masterCode.kind = .master(isHidden: false)
            endTime = .now
            pauseTimer()
        }
        print("Guess Pegs: \(getColors(from: guess.pegs))")
        guess.reset()
    }
    
    func changeGuessPeg(at index: Int) {
        let existingPeg = guess.pegs[index]
        if let indexOfExistingPegInPegChoicesArray = pegChoices.firstIndex(of: existingPeg) {
            let newPeg = pegChoices[(indexOfExistingPegInPegChoicesArray + 1) % pegChoices.count]
            guess.pegs[index] = newPeg
        }
        else {
            guess.pegs[index] = pegChoices.first ?? Peg.missing
        }
    }
    
    func setGuessPeg(_ peg: Peg, at index: Int) {
        guard guess.pegs.indices.contains(index) else { return }
        guess.pegs[index] = peg
    }
    
    func restartGame() {
        let numPegs = Int.random(in: 3...6)
        self.masterCode = Code(kind: .master(isHidden: true), numPegs: numPegs)
        print("Peg choices: \(getColors(from: pegChoices))")
        masterCode.randomize(from: pegChoices, for: numPegs)
        print("Masterr code pegs: \(getColors(from: masterCode.pegs))")
        guess.pegs = Array(repeating: Peg.missing, count: numPegs)
        attempts.removeAll()
        startTime = .now
        endTime = nil
        elapsedTime = 0
        isOver = false
    }
}
