//
//  GameSummary.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 1/12/26.
//

import SwiftUI

struct GameSummary: View {
    // MARK: Data in
    let game: CodeBreaker
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(game.name).font(.title)
            PegChooser(choices: game.pegChoices, onChoose: nil)
                .frame(maxHeight: 50)
            Text("^[\(game.attempts.count) attempt](inflect: true)")
        }

    }
}

#Preview(traits: .swiftData) {    List {
        GameSummary(game: CodeBreaker(name: "Preview", pegChoices: [.orange, .green, .blue, .brown]))
    }
    List {
        GameSummary(game: CodeBreaker(name: "Preview", pegChoices: [.orange, .green, .blue, .brown]))
    }
    .listStyle(.plain)
}
