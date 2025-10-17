//
//  ExpandingTextView.swift
//  ExpandingTextView
//
//  Created by Timothy Czyrnyj on 2025-10-13.
//

import SwiftUI

struct ExpandingTextView: View {
    @Binding var text: String
    @Binding var isComposing: Bool
    @FocusState private var isFocused: Bool
    var body: some View {
        TextField("Compose message...",
                  text: $text,
                  axis: .vertical)
        .focused($isFocused)
        .lineLimit(isComposing ? 1...5 : 1...1)
        .onChange(of: isFocused) {
            isComposing = isFocused
        }
        .onChange(of: isComposing) {
            if isComposing == false {
                isFocused = false
            }
        }
    }
}
