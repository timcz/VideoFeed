//
//  DraggableFullScreen.swift
//  SwipeView
//
//  Created by Timothy Czyrnyj on 2025-10-15.
//

import SwiftUI

enum DragDirection {
    case forward
    case backward
}

struct DraggableFullScreen<Content: View>: View {
    init(isPresented: Binding<Bool>, canAdvance: Bool, canRetreat: Bool, direction: Binding<DragDirection>, dismissThreshold: CGFloat = 150, velocityThreshold: CGFloat = 800, onDismiss: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self._isPresented = isPresented
        self.canAdvance = canAdvance
        self.canRetreat = canRetreat
        self._direction = direction
        self.dismissThreshold = dismissThreshold
        self.velocityThreshold = velocityThreshold
        self.onDismiss = onDismiss
        self.content = content()
    }
    
    @Binding var isPresented: Bool
    @Binding var direction: DragDirection

    let canAdvance: Bool
    let canRetreat: Bool

    /// Minimum upward translation (points) required to dismiss when gesture ends.
    var dismissThreshold: CGFloat = 150

    /// Minimum upward velocity required to dismiss instantly (points/sec).
    var velocityThreshold: CGFloat = 800

    /// Optional callback called when dismissed.
    var onDismiss: (() -> Void)?

    private let content: Content

    @State private var offsetY: CGFloat = 0
    @State private var dragActive = false

    var body: some View {
        GeometryReader { geo in
            if isPresented {
                content
                    .frame(width: geo.size.width, height: geo.size.height)
                    .offset(y: offsetY)
                    .gesture(dragGesture(for: geo.size.height))
                    .onAppear {
                        offsetY = 0
                    }
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Gestures & Helpers

    private func dragGesture(for height: CGFloat) -> some Gesture {
        DragGesture()
            .onChanged { value in
                dragActive = true
                let proposed = value.translation.height
                withAnimation(.interactiveSpring(response: 0.35, dampingFraction: 0.8, blendDuration: 0.25)) {
                    offsetY = proposed
                }
                direction = proposed > 0 ? .forward : .backward
            }
            .onEnded { value in
                dragActive = false

                let endTranslation = value.translation.height
                let predicted = value.predictedEndTranslation.height
                let endVelocity = value.velocity?.height ?? (predicted - endTranslation) // fallback

                // If predicted or actual translation crosses threshold upwards OR velocity is high upwards -> dismiss
                if canRetreat,
                    endTranslation < -dismissThreshold
                    || predicted < -dismissThreshold
                    || endVelocity < -velocityThreshold {
                    // animate off-screen
                    withAnimation(.interactiveSpring(response: 0.45, dampingFraction: 0.85)) {
                        offsetY = -height - 50
                    }
                    // Delay final state flip slightly so animation can run
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                        dismiss()
                    }
                } else if canAdvance,
                            endTranslation > dismissThreshold
                            || predicted > dismissThreshold
                            || endVelocity > velocityThreshold {
                    withAnimation(.interactiveSpring(response: 0.45, dampingFraction: 0.9)) {
                        offsetY = height + 50
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                        dismiss()
                    }
                } else {
                    // snap back
                    withAnimation(.interactiveSpring(response: 0.45, dampingFraction: 0.9)) {
                        offsetY = 0
                    }
                }
            }
    }

    private func dismiss() {
        isPresented = false
        onDismiss?()
    }
}

// MARK: - DragGesture.Value velocity helper
// ChatGPT: DragGesture.Value doesn't publish velocity directly prior to iOS 17, so this helps compatibility
fileprivate extension DragGesture.Value {
    
    var velocity: CGSize? {

        let dt: CGFloat = 1/0.016 // assume 60 FPS delta roughly (approx) -> 60 frames/sec, not exact but usable as heuristic
        let vx = (predictedEndTranslation.width - translation.width) * dt
        let vy = (predictedEndTranslation.height - translation.height) * dt
        return CGSize(width: vx, height: vy)
    }
}

#if DEBUG
struct DraggableFullScreen_Previews: PreviewProvider {

    struct Demo: View {
        @State private var shown = true
        @State private var isForward: Bool = true
        @State private var canDismiss = true
        @State private var direction: DragDirection = .forward

        var body: some View {
            ZStack {
                Color.gray.opacity(0.2).ignoresSafeArea()

                Button("Present") {
                    withAnimation {
                        shown = true
                    }
                }

                DraggableFullScreen(isPresented: $shown, canAdvance: canDismiss, canRetreat: canDismiss, direction: $direction, onDismiss: {
                    print("Dismissed")
                }
                ) {
                    VStack(spacing: 16) {
                        // handle
                        RoundedRectangle(cornerRadius: 2.5)
                            .frame(width: 48, height: 5)
                            .opacity(0.6)
                            .padding(.top, 12)
                        Text("Draggable Fullscreen")
                            .font(.title)
                            .bold()
                        Spacer()
                        Text(
                            "Drag up to dismiss.\nTry a quick flick or drag past the threshold."
                        )
                        .multilineTextAlignment(.center)
                        .padding()
                        Spacer()
                    }

                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.teal)
                    .foregroundColor(.primary)
                }
            }
        }
            
    }

    static var previews: some View {
        Demo()
    }
}
#endif
