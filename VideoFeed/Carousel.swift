//
//  Caroursel.swift
//  VideoFeed
//
//  Created by Timothy Czyrnyj on 2025-10-16.
//

import SwiftUI

struct Carousel: View {
    enum ViewState {
        case current
        case previous
        case next
        
        func zIndex(direction: DragDirection) -> Double {
            switch (self) {
                case .current:
                return 0
            case .previous:
                return direction == .forward ? -2 : -1
            case .next:
                return direction == .backward ? -2 : -1
            }
        }
    }

    
    @Binding var viewStates: [ViewState]
    private var contents: [AnyView]
    let canAdvance: Bool
    let canRewind: Bool
    @State var presented: [Bool] = Array(repeating: true, count: 3)
    @State var direction: DragDirection = .forward
    
    init(
        viewStates: Binding<[Carousel.ViewState]>,
        canAdvance: Bool,
        canRewind: Bool,
        @ViewBuilder content0: () -> some View,
        @ViewBuilder content1: () -> some View,
        @ViewBuilder content2: () -> some View)
    {
        self._viewStates = viewStates
        self.canAdvance = canAdvance
        self.canRewind = canRewind
        contents = [
            AnyView(content0()),
            AnyView(content1()),
            AnyView(content2())
        ]
    }
    
    let colours = [Color.cyan, Color.green, Color.blue]
    var body: some View {
        ZStack {
            ForEach(0..<3) { index in
                // Index 0 ------------------
                DraggableFullScreen(isPresented: $presented[index], canAdvance: canAdvance, canRetreat: canRewind, direction: $direction)
                {
                    updateViewStates(dismissed: index, direction: direction)
                    DispatchQueue.main.async() {
                        presented[index] = true
                    }
                    
                } content: {
                    contents[index]
                }.zIndex(viewStates[index].zIndex(direction: direction))
            }
        }
        .onChange(of: direction) {
            print("Draggin: \(direction == .forward ? "forward" : "backward")")
            print("Can Advance: \(canAdvance ? "True": "False")")
            print("Can Rewind: \(canRewind ? "True": "False")")
        }
    }
    
    private func updateViewStates(dismissed: Int, direction: DragDirection) {
        guard let nextIndex = viewStates.firstIndex(of: .next),
              let prevIndex = viewStates.firstIndex(of: .previous) else {
            fatalError("internal error - viewStates not consistent")
        }
        
        var states: [Int: ViewState] = [:]
        switch direction {
        case .forward:
            states[dismissed] = .previous
            states[nextIndex] = .current
            states[prevIndex] = .next
        case .backward:
            states[dismissed] = .next
            states[nextIndex] = .previous
            states[prevIndex] = .current
        }
        guard let s0 = states[0], let s1 = states[1], let s2 = states[2] else {
            fatalError("States are inconsistent")
        }
        viewStates = [s0, s1, s2]
    }
}

#if DEBUG
struct Carousel_Previews: PreviewProvider {
    
    struct Demo: View {
        @State var viewStates: [Carousel.ViewState] = [.current, .next, .previous]
        @State var canAdvance: Bool = true
        @State var canRewind: Bool = true
        var body: some View {
            Carousel(viewStates: $viewStates, canAdvance: canAdvance, canRewind: canRewind) {
                Text("Hello world 1").frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.red)
            } content1: {
                Text("Hello world 2").frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.blue)
            } content2: {
                Text("Hello world 3").frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.green)
            }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    static var previews: some View {
        Demo()
    }
}
#endif
