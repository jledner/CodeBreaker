//
//  GameEditor.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 1/13/26.
//

import SwiftUI

struct GameEditor: View {
    
    // MARK: Fucntion in
    @Environment(\.dismiss) var dismiss
    
    // MARK: Data shared with me
    @Bindable var game: CodeBreaker
    
    // MARK: Action function
    let onChoose: () -> Void
    
    // MARK: Data owned by me
    @State private var showInvalidGameAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $game.name)
                        .autocapitalization(.words)
                        .autocorrectionDisabled(false)
                        .onSubmit {
                            done()
                        }
                }
                Section("Pegs") {
                    PegChoicesChooser(pegChoices: $game.pegColorChoices)
                }
            }
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            done()
                        }
                        .alert("Invalid game", isPresented: $showInvalidGameAlert) {
                            Button("OK") {
                                showInvalidGameAlert = false
                            }
                        } message: {
                            Text("A game msut have a name and more than one unique peg")
                        }
                    }
                    
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }
        }
    }
    
    func done() {
        if game.isValid {
            dismiss()
            onChoose()
        } else {
            showInvalidGameAlert = true
        }
    }
}

#Preview(traits: .swiftData) {
    @Previewable var game = CodeBreaker(name: "Preview", pegChoices: [.orange, .green, .blue, .brown])
    GameEditor(game: game) {
        print("game name changed to \(game.name)")
        print("game pegs changed to \(game.pegChoices)")
    }
}
