//
//  CodeBreaker.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/26/25.
//

import Foundation
import SwiftUI

typealias Peg = Color

extension Peg {
    static let missing = Color.clear
}

struct CodeBreaker {
    var masterCode: Code
    var guess: Code
    var attempts: [Code] = []
    let pegChoices: [Peg]
    
    init(pegChoices: [Peg] = [.green, .blue, .yellow, .red], numPegs: Int) {
        self.masterCode = Code(kind: .master, numPegs: numPegs)
        self.guess = Code(kind: .guess, numPegs: numPegs)
        self.pegChoices = pegChoices
        masterCode.randomize(from: pegChoices, for: numPegs)
    }
    
    mutating func attemptGuess(){
        var attempt = guess
        let missingPegs: [Peg] = Array(repeating: Peg.missing, count: pegChoices.count)
        let alreadyAttempted = attempts.first(where: {$0.pegs == attempt.pegs})
        
        if alreadyAttempted == nil, attempt.pegs != missingPegs {
            attempt.kind = .attempt(guess.match(against: masterCode))
            attempts.append(attempt)
        }
    }
    
    mutating func changeGuessPeg(at index: Int) {
        let existingPeg = guess.pegs[index]
        if let indexOfExistingPegInPegChoicesArray = pegChoices.firstIndex(of: existingPeg) {
            let newPeg = pegChoices[(indexOfExistingPegInPegChoicesArray + 1) % pegChoices.count]
            guess.pegs[index] = newPeg
        }
        else {
            guess.pegs[index] = pegChoices.first ?? Code.missing
        }
    }
    
    mutating func restartGame() {
        let numPegs = Int.random(in: 3...6)
        self.masterCode = Code(kind: .master, numPegs: numPegs)
        masterCode.randomize(from: pegChoices, for: numPegs)
        guess.pegs = Array(repeating: Peg.missing, count: numPegs)
        attempts.removeAll()
    }
}

struct Code {
    var kind: Kind
    var pegs: [Peg]
    
    init(kind: Kind, numPegs: Int) {
        self.kind = kind
        self.pegs = Array(repeating: Peg.missing, count: numPegs)
    }
    
    static let missing: Peg = .clear
    
    enum Kind : Equatable {
        case guess
        case attempt([Match])
        case master
        case unknown
    }
    
    mutating func randomize(from pegChoices: [Peg], for numPegs: Int) {
        for index in 0..<numPegs {
            pegs[index] = pegChoices.randomElement() ?? Code.missing
        }
    }
    
    var matches: [Match]? {
        switch kind {
        case .attempt(let matches): return matches
        default: return nil
        }
    }
    
    func match(against otherCode: Code) -> [Match] {
        var pegsToMatch = otherCode.pegs
        
        let backwardsExactMatches = pegs.indices.reversed().map { index in
            if pegsToMatch.count > index, pegsToMatch[index] == pegs[index] {
                pegsToMatch.remove(at: index)
                return Match.exact
            }
            else {
                return .nomatch
            }
        }
        let exactMatches = Array(backwardsExactMatches.reversed())
        
        return pegs.indices.map { index in
            if exactMatches[index] != .exact, let matchIndex = pegsToMatch.firstIndex(of: pegs[index]) {
                pegsToMatch.remove(at: matchIndex)
                return Match.inexact
            }
            else {
                return exactMatches[index]
            }
        }
    }
}

