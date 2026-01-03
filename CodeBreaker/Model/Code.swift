//
//  Code.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/29/25.
//


import Foundation
import SwiftUI

struct Code {
    var kind: Kind
    var pegs: [Peg]
    
    init(kind: Kind, numPegs: Int) {
        self.kind = kind
        self.pegs = Array(repeating: Peg.missing, count: numPegs)
    }
    
    static var missing: Peg = .missing
    
    enum Kind : Equatable {
        case guess
        case attempt([Match])
        case master(isHidden: Bool)
        case unknown
    }
    
    mutating func randomize(from pegChoices: [Peg], for numPegs: Int) {
        for index in 0..<numPegs {
            pegs[index] = pegChoices.randomElement() ?? Peg.missing
        }
    }
    
    mutating func reset(){
        pegs = Array(repeating: Code.missing, count: pegs.count)
    }
    
    var matches: [Match]? {
        switch kind {
        case .attempt(let matches): return matches
        default: return nil
        }
    }
    
    var isHidden: Bool {
        switch kind {
        case .master(let isHidden): return isHidden
        default: return false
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
