//
//  PegView.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/29/25.
//

import SwiftUI

struct PegView: View {
    // MARK: Data in
    let peg: Peg
    
    // MARK: - Body
    
    let pegShape = Circle()
    
    var body: some View {
        pegShape
            .overlay {
                if peg == Code.missing {
                    pegShape
                }
                Text(peg.string)
                    .font(Font.largeTitle)
            }
            .contentShape(pegShape)
            .aspectRatio(1, contentMode: .fit)
            .foregroundStyle(peg.color)
        }
}

#Preview {
    PegView(
        peg: Peg.color(.red),
    )
    .padding()
}
