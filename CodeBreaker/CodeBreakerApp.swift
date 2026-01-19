//
//  CodeBreakerApp.swift
//  CodeBreaker
//
//  Created by Jake Ledner on 12/23/25.
//

import SwiftUI
import SwiftData

@main
struct CodeBreakerApp: App {
    var body: some Scene {
        WindowGroup {
            GameChooser()
                .modelContainer(for: CodeBreaker.self)
        }
    }
}
