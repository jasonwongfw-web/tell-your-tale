//
//  ContentView.swift
//  Final Proj
//
//  Created by Jason Wong on 12/3/26.
//

import SwiftUI

struct ContentView: View {
    @State private var authViewModel = AuthViewModel()

    var body: some View {
        Group {
            if authViewModel.user != nil {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .environment(authViewModel)
    }
}

#Preview {
    ContentView()
}
