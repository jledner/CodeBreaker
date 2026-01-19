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
                if peg.first != "#" {
                    Text(peg)
                        .font(Font.largeTitle)
                        .animation(nil)
                }
            }
            .contentShape(pegShape)
            .aspectRatio(1, contentMode: .fit)
            .foregroundStyle(Color(hex: peg) ?? .clear)
        }
}

#Preview {
    PegView(
        peg: Color.blue.hex()
    )
    .padding()
}
