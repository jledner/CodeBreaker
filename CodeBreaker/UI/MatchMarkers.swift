//
//  MatchMarkers.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/23/25.
//

import SwiftUI

enum Match {
    case nomatch
    case exact
    case inexact
}

struct MatchMarkers: View {
    // MARK: Data In
    let matches: [Match]
    
    // MARK: - Body
    
    var body: some View {
        HStack {
            matchMarkerViewBuilder(peg1: 0, peg2: 1)
            matchMarkerViewBuilder(peg1: 2, peg2: 3)
            matchMarkerViewBuilder(peg1: 4, peg2: 5)
        }
    }
    
    @ViewBuilder
    func matchMarkerViewBuilder(peg1: Int, peg2: Int) -> some View {
        VStack {
            matchMarker(peg: peg1)
            matchMarker(peg: peg2)
        }
    }
    
    func matchMarker(peg: Int) -> some View {
        let exactCount = matches.count { $0 == .exact }
        let foundCount = matches.count { $0 != .nomatch }
        
        return Circle()
            .fill(exactCount > peg ? Color.primary : Color.clear)
            .strokeBorder(foundCount > peg ? Color.primary : Color.clear, lineWidth: 2)
            .aspectRatio(1, contentMode: .fit)
    }
}

struct MatchMarkersPreview: View {
    let sampleMatches: [Match]

    var body: some View {
        HStack {
            ForEach(sampleMatches.indices, id: \.self){ index in
                Circle()
            }
            MatchMarkers(matches: sampleMatches)
        }
        .padding()

    }
}

#Preview {
    VStack {
        MatchMarkersPreview(sampleMatches: [])
        MatchMarkersPreview(sampleMatches: [.exact, .inexact, .inexact])
        MatchMarkersPreview(sampleMatches: [.exact, .nomatch, .nomatch])
        MatchMarkersPreview(sampleMatches: [.exact, .inexact, .exact, .inexact])
        MatchMarkersPreview(sampleMatches: [.exact, .inexact, .exact, .nomatch])
        MatchMarkersPreview(sampleMatches: [.exact, .inexact, .nomatch, .nomatch])
        MatchMarkersPreview(sampleMatches: [.exact, .exact, .exact, .inexact, .nomatch, .nomatch])
        MatchMarkersPreview(sampleMatches: [.exact, .exact, .exact, .inexact, .inexact, .inexact])
        MatchMarkersPreview(sampleMatches: [.exact, .exact, .exact, .inexact, .inexact, .inexact])
        MatchMarkersPreview(sampleMatches: [.exact, .exact, .exact, .inexact, .inexact, .inexact])
    }

}
