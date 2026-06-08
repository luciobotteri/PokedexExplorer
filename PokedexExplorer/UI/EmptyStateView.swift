//
//  EmptyStateView.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import SwiftUI

struct EmptyStateView: View {
    let title: String
    let message: String
    
    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: "magnifyingglass",
            description: Text(message)
        )
    }
}

#Preview {
    EmptyStateView(
        title: "No Pokémon found",
        message: "Try searching by another name."
    )
}
