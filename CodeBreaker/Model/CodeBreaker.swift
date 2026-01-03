//
//  CodeBreaker.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/26/25.
//

import Foundation
import SwiftUI

extension Peg {
    var color: Color {
        switch self {
        case .color(let c): return c
        case .emoji: return .white
        case .missing: return .clear
        }
    }
    
    var string: String {
        switch self {
        case .color: return ""
        case .emoji(let s): return s
        case .missing: return ""
        }
    }
}

enum Peg: Equatable, Hashable {
    case color(Color)
    case emoji(String)
    case missing
}

enum GameType: CaseIterable {
    case color
    case emoji
}

struct CodeBreaker {
    var gameType: GameType
    var masterCode: Code
    var guess: Code
    var attempts: [Code] = []
    var pegChoices: [Peg]
    
    var isOver: Bool {
        attempts.last?.pegs == masterCode.pegs
    }
    
    /// MARK - Initialize to color game when no arguments are provided
    init(numPegs: Int) {
        gameType = .color
        pegChoices = [.red, .green, .blue, .yellow].map { Peg.color($0) }
        masterCode = Code(kind: .master(isHidden: true), numPegs: numPegs)
        guess = Code(kind: .guess, numPegs: numPegs)
        masterCode.randomize(from: pegChoices, for: numPegs)
        print(masterCode)
    }
    
//    /// MARK - Initialize to emoji game when array of strings is provided as argument
//    init(numPegs: Int, emojis: [String]) {
//        gameType = .emoji
//        pegChoices = emojis.map { Peg.emoji($0) }
//        masterCode = Code(kind: .master(isHidden: true), numPegs: numPegs)
//        guess = Code(kind: .guess, numPegs: numPegs)
//        masterCode.randomize(from: pegChoices, for: numPegs)
//        print(masterCode)
//    }
//    
//    /// MARK - Initialize to color game when array of colors is provided as argument
//    init(numPegs: Int, colors: [Color]) {
//        gameType = .color
//        pegChoices = colors.map { Peg.color($0) }
//        masterCode = Code(kind: .master(isHidden: true), numPegs: numPegs)
//        guess = Code(kind: .guess, numPegs: numPegs)
//        masterCode.randomize(from: pegChoices, for: numPegs)
//        print(masterCode)
//    }
    
    mutating func attemptGuess(){
        var attempt = guess
        let missingPegs: [Peg] = Array(repeating: Peg.missing, count: pegChoices.count)
        let alreadyAttempted = attempts.first(where: {$0.pegs == attempt.pegs})
        
        if alreadyAttempted == nil, attempt.pegs != missingPegs {
            attempt.kind = .attempt(guess.match(against: masterCode))
            attempts.append(attempt)
        }
        if isOver {
            masterCode.kind = .master(isHidden: false)
        }
        guess.reset()
    }
    
    mutating func changeGuessPeg(at index: Int) {
        let existingPeg = guess.pegs[index]
        if let indexOfExistingPegInPegChoicesArray = pegChoices.firstIndex(of: existingPeg) {
            let newPeg = pegChoices[(indexOfExistingPegInPegChoicesArray + 1) % pegChoices.count]
            guess.pegs[index] = newPeg
        }
        else {
            guess.pegs[index] = pegChoices.first ?? Peg.missing
        }
    }
    
    mutating func setGuessPeg(_ peg: Peg, at index: Int) {
        guard guess.pegs.indices.contains(index) else { return }
        guess.pegs[index] = peg
    }
    
    mutating func restartGame() {
        let numPegs = Int.random(in: 3...6)
        self.gameType = GameType.allCases.randomElement()!
        if (self.gameType == .color) {
            self.pegChoices = [.red, .green, .blue, .yellow].map { Peg.color($0) }
        }
        else {
            self.pegChoices = ["🐶", "🐱", "🐭", "🐹"].map { Peg.emoji($0) }
        }
        self.masterCode = Code(kind: .master(isHidden: true), numPegs: numPegs)
        masterCode.randomize(from: pegChoices, for: numPegs)
        print(masterCode)
        guess.pegs = Array(repeating: Peg.missing, count: numPegs)
        attempts.removeAll()
    }
}



