//
//  DetailSectionView.swift
//  Test
//
//  Created by Lucio Botteri on 01/06/26.
//

import SwiftUI

struct DetailSectionView: View {
    let title: String
    let values: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            
            if values.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .italic()
            } else {
                Text(values.joined(separator: " • "))
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading, spacing: 20) {
        DetailSectionView(title: "Types", values: ["Fire", "Flying"])
        DetailSectionView(title: "Abilities", values: [])
    }
    .padding()
}
#endif
