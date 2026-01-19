//
//  PegChooser.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/30/25.
//

import SwiftUI

struct PegChooser: View {
    // MARK: Data In
    let choices: [Peg]
    
    // MARK: Data Owned by Me
    static let maxHeight: CGFloat = 90
    
    // MARK: Data Out Function
    let onChoose: ((Peg) -> Void)?
    
    // MARK: - Body
    
    var body: some View {
            HStack {
                ForEach(choices, id: \.self) { peg in
                    Button {
                        onChoose?(peg)
                    } label: {
                        PegView(peg: peg)
                    }
                }
            }
    }
}
