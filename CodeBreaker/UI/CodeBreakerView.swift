//
//  ContentView.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/23/25.
//

import SwiftUI

struct CodeBreakerView: View {
    // MARK: Data In
    @Environment(\.scenePhase) var scenePhase
    
    // MARK: Data Shared with Me
    let game: CodeBreaker
    
    // MARK: Data Owned By Me
    @State private var selection: Int = 0
    @State private var restarting = false
    @State private var hideMostRecentMarkets = false
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            CodeView(code: game.masterCode)
                .transaction { transaction in
                    if game.masterCode.isHidden {
                        transaction.animation = nil
                    }
                }
            ScrollView {
                if !game.isOver || restarting {
                    CodeView(code: game.guess, selection: $selection) {
                        Button("Guess", action: guess)
                            .flexibleSystemFont(minimum: 15)
                    }
                    .animation(nil, value: game.attempts.count)
                    .opacity(restarting ? 0 : 1)
                }
                ForEach(game.attempts, id: \.pegs) { attempt in
                    CodeView(code: attempt) {
                        let showMarkers = !hideMostRecentMarkets || attempt.pegs == game.attempts.first?.pegs
                        if showMarkers,let matches = attempt.matches {
                            MatchMarkers(matches: matches)
                        }
                    }
                    .transition(.attempt(game.isOver))
                }
            }
            if !game.isOver {
                PegChooser(choices: game.pegChoices, onChoose: changePegAtSelection)
                    .transition(.pegChooser)
                    .frame(maxHeight: PegChooser.maxHeight)
            }
        }
        .trackElapsedTime(in: game)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                restartGame
            }
            ToolbarItem {
                ElapsedTime(startTime: game.startTime, endTime: game.endTime, elapsedTime: game.elapsedTime)
                    .monospaced()
                    .lineLimit(1)
            }
        }
        .padding()
    }
        
    
    func changePegAtSelection(to peg: Peg) {
        game.setGuessPeg(peg, at: selection)
        selection = (selection + 1) % game.masterCode.pegs.count
    }

    func guess() {
        withAnimation(.guess) {
            game.attemptGuess()
            selection = 0
            hideMostRecentMarkets = true
        } completion: {
            withAnimation(.guess) {
                hideMostRecentMarkets = false
            }
        }
    }
    
    var restartGame: some View {
        Button("Restart Game", systemImage: "arrow.circlepath") {
            withAnimation(.restart) {
                restarting = true
            } completion: {
                withAnimation(.restart) {
                    game.restartGame()
                    selection = 0
                    restarting = false
                }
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

extension View {
    func trackElapsedTime(in game: CodeBreaker) -> some View {
        self.modifier(ElapsedTimeTracker(game: game))
    }
}

extension CodeBreaker {
    convenience init(name: String = "Code Breaker", pegChoices: [Color]) {
        self.init(name: name, pegChoices: pegChoices.map { $0.hex() })
    }
    
    var pegColorChoices: [Color] {
        get { pegChoices.map { Color(hex: $0) ?? .clear }}
        set { pegChoices = newValue.map { $0.hex() }}
    }
}

struct ElapsedTimeTracker: ViewModifier {
    @Environment(\.scenePhase) var scenePhase
    let game: CodeBreaker
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                game.startTimer()
            }
            .onDisappear {
                game.pauseTimer()
            }
            .onChange(of: game) { oldGame, newGame in
                oldGame.pauseTimer()
                newGame.startTimer()
            }
            .onChange(of: scenePhase) {
                switch scenePhase {
                case .active: game.startTimer()
                case .background: game.pauseTimer()
                default: break
                }
            }

    }
}

#Preview {
    @Previewable @State var game = CodeBreaker(pegChoices: [.blue, .red, .gray])
    NavigationStack {
        CodeBreakerView(game: game)
    }
}
