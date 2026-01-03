//
//  ContentView.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/23/25.
//

import SwiftUI

struct CodeBreakerView: View {
    
    // MARK: Data in
    @Environment(\.words) var words
    
    // MARK: Data Owned By Me
    @State private var game = CodeBreaker(numPegs: 6)
    @State private var selection: Int = 0
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            CodeView(code: game.masterCode)
            ScrollView {
                if !game.isOver {
                    CodeView(code: game.guess, selection: $selection) {
                        guessButton
                    }
                }
                ForEach(game.attempts.indices.reversed(), id: \.self) { index in
                    CodeView(code: game.attempts[index]) {
                        if let matches = game.attempts[index].matches {
                            MatchMarkers(matches: matches)
                        }
                    }
                }
            }
            PegChooser(choices: game.pegChoices) { peg in
                game.setGuessPeg(peg, at: selection)
                selection = (selection + 1) % game.masterCode.pegs.count
            }
            restartGame
        }
        .padding()
    }

    
    var guessButton: some View {
        Button("Guess") {
            withAnimation {
                game.attemptGuess()
                selection = 0
            }
            print("random word = \(words.random(length: 5) ?? "none")")
        }
        .font(.system(size: GuessButton.maxFontSize))
        .minimumScaleFactor(GuessButton.scaleFactor)
    }
    
    var restartGame: some View {
        Button("Restart Game") {
            withAnimation {
                game.restartGame()
            }
        }
        .font(.system(size: RestartGameButton.minFontSize))
        .minimumScaleFactor(RestartGameButton.scaleFactor)
    }
    
    
    struct GuessButton {
        static let minFontSize: CGFloat = 8
        static let maxFontSize: CGFloat = 80
        static let scaleFactor =  minFontSize / maxFontSize
    }
    
    struct RestartGameButton {
        static let minFontSize: CGFloat = 20
        static let maxFontSize: CGFloat = 100
        static let scaleFactor =  minFontSize / maxFontSize
    }

}

extension Color {
    static func gray(_ brightness: CGFloat) -> Color {
        return Color(hue: 148/360, saturation: 0, brightness: brightness)
    }
}

#Preview {
    CodeBreakerView()
}
