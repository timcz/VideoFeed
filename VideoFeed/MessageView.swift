//
//  MessageView.swift
//  ExpandingTextView
//
//  Created by Timothy Czyrnyj on 2025-10-13.
//

import SwiftUI

public struct MessageView: View {
    @State var message: String = ""
    @State var isComposingMessage: Bool = false

    var showReactions: Bool {
        message.isEmpty
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            if isComposingMessage {
                Color.black.opacity(0.5)
                    .onTapGesture {
                        isComposingMessage = false
                    }
                    .ignoresSafeArea()
                    .ignoresSafeArea(.keyboard)
                    .transition(.opacity)
                    
                
            }
            HStack {
                HStack(alignment: .bottom) {
                    ExpandingTextView(
                        text: $message,
                        isComposing: $isComposingMessage
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                    
                    Button("✈️") {
                        print("Sending message: \"\(message)\"...")
                        message = ""
                        isComposingMessage = false
                    }
                    .opacity(message.isEmpty ? 0 : 1)
                    .animation(.easeInOut(duration: 0.2), value: message.isEmpty)
                    .padding()
                }
                .background(
                    Color.white.opacity(0.8)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12).stroke(
                        Color.black.opacity(0.6),
                        lineWidth: 2
                    )
                )
                
                if !isComposingMessage {
                    ReactionButtons().transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge:.trailing)).combined(with: .opacity))
                }
            }
            .padding()
        }.animation(.easeInOut, value: isComposingMessage)
    }
}

struct ReactionButtons: View {
    var body: some View {
        HStack(spacing: 8) {
            Button("❤️") {}
            Button("✈️") {}
        }
    }
}

