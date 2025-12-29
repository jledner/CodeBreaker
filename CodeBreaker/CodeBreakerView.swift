//
//  ContentView.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/23/25.
//

import SwiftUI

struct CodeBreakerView: View {
    @State var game = CodeBreaker(pegChoices: [.brown, .yellow, .orange], numPegs: 6)
    
    var body: some View {
        VStack {
            view(for: game.masterCode)
            ScrollView {
                view(for: game.guess)
                ForEach(game.attempts.indices.reversed(), id: \.self) { index in
                    view(for: game.attempts[index])
                }
            }
            restartGame
        }
        .padding()
    }
    
    var guessButton: some View {
        Button("Guess") {
            withAnimation {
                game.attemptGuess()
            }
        }
        .font(.system(size: 80))
        .minimumScaleFactor(0.1)
    }
    
    var restartGame: some View {
        Button("Restart Game") {
            withAnimation {
                game.restartGame()
            }
        }
        .font(.system(size: 24))
        .minimumScaleFactor(0.1)
    }
    
    func view(for code: Code) -> some View {
        HStack(spacing: 10) {
            ForEach(code.pegs.indices, id: \.self) {index in
                RoundedRectangle(cornerRadius: 10)
                    .overlay {
                        if code.pegs[index] == Code.missing {
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(.gray)
                        }
                    }
                    .contentShape(Rectangle())
                    .aspectRatio(1, contentMode: .fit)
                    .foregroundStyle(code.pegs[index])
                    .onTapGesture {
                        if code.kind == .guess {
                            game.changeGuessPeg(at: index)
                        }
                    }
            }
            if let matches = code.matches {
                MatchMarkers(matches: matches)
                    .overlay {
                        if code.kind == .guess {
                            guessButton
                        }
                    }
            }
            else {
                RoundedRectangle(cornerRadius: 10)
                    .foregroundStyle(Color.clear)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        if code.kind == .guess {
                            guessButton
                        }
                    }
            }
        }
    }
}

#Preview {
    CodeBreakerView()
}
