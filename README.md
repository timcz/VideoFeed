# Video Feed Application

## Overview

This document describes the architecture and design decisions behind the implementation of a Swift-based iOS video feed application.  
The goal of this project is to create a smooth, scrollable, and performant experience similar to modern short-video platforms (e.g., TikTok, Instagram Reels) using SwiftUI and AVFoundation.

---

## Objectives

### Functional Requirements

- Display a vertically scrollable list of short videos.
- Snap precisely to individual video views.
- Automatically begin playback when a video becomes the primary (centered) view.
- Preload the next and previous videos for seamless playback transitions.
- Prevent scrolling past available videos or before the next video is ready.
- Allow bi-directional scrolling (forward and backward).

### Performance Requirements

- Maintain smooth animations at 60 FPS.
- Minimize memory usage by reusing AVPlayer instances.
- Prevent unnecessary creation/deallocation of AVPlayer objects.
- Efficiently handle buffering and preloading to avoid playback stalls.

---

## System Architecture

### High-Level Structure

The application is composed of three main layers:

1. **UI Layer (SwiftUI Views)** - Responsible for user interaction, gesture handling, and presenting video content.
2. **Playback Layer (AVFoundation Integration)** - Handles AVPlayer lifecycle, item management, and playback events.
3. **Data Layer (Media Management)** - Tracks the current, next, and previous video items and coordinates loading and prefetching.

---

## UI Design

### Scrolling and Snapping

- Implemented with SwiftUI gesture detection and animation primitives.
- The scroll position is estimated based on the user's drag gesture to determine whether to transition to the next or previous video.
- Transitions use custom animations to move the current view off-screen and bring the next one into view.
- A flag prevents scrolling before the next video is ready to ensure immediate playback.

### View Composition

A three-view carousel structure enables instant display of preloaded content:

- **Current View** - Displays the actively playing video.
- **Next View** - Preloads the upcoming video, showing its first frame.
- **Previous View** - Holds the last-viewed video for reverse scrolling.

Z-index ordering is dynamically adjusted based on scroll direction to avoid hierarchy changes during transitions.

---

## Playback Design

### AVPlayer Reuse Strategy

To reduce memory churn, three AVPlayer instances are reused:

- Each corresponds to one of the carousel views (previous, current, next).
- When the user scrolls, only one AVPlayerItem is replaced.
- The "former current" video becomes the opposite directional slot (e.g., after swiping forward, it becomes the previous view).

### Looping

Each AVPlayer is wrapped by an `EndlessPlayer` class that observes playback completion events and restarts the video seamlessly.

### Readiness Control

The app observes `AVPlayerItem.status` to determine readiness. Scrolling and playback state changes are gated on readiness to ensure fluid transitions without buffering delays.

---

## Data Architecture

### MediaService

Responsible for managing the logical state of playback:

- Tracks which items are current, next, and previous.
- Coordinates with the UI layer when transitioning between items.
- Triggers prefetching of upcoming video streams.

### PlaylistSource

Handles fetching and providing a list of video URLs or HLS manifests to be displayed in the feed.  
In a production system, this could be extended to:

- Dynamically load additional videos on demand.
- Prioritize prefetching based on user behavior.

### Adaptive Streaming

Currently relies on iOS's native HLS implementation for bitrate adaptation.  
Future improvements could include:

- Parsing HLS manifests manually for fine-grained control.
- Adjusting quality based on observed buffering, network type, or player readiness times.

---

## Class and Component Summary

| Component                   | Description                                                                                           |
| --------------------------- | ----------------------------------------------------------------------------------------------------- |
| **MediaService**            | Manages the current, next, and previous media items. Coordinates updates with UI and playback layers. |
| **PlaylistSource**          | Fetches the list of video streams (e.g., HLS URLs).                                                   |
| **EndlessPlayer**           | Wraps an AVPlayer to provide looping playback behavior.                                               |
| **ContentView**             | Main SwiftUI view that ties together playback and UI state.                                           |
| **Carousel**                | Maintains three video views and manages forward/backward transitions.                                 |
| **DraggableFullScreenView** | Enables draggable transitions off-screen (e.g., for dismiss or navigation).                           |
| **VideoPlayerView**         | SwiftUI-compatible wrapper around `AVPlayerViewController`.                                           |
| **MessageView**             | Displays interactive overlays (e.g., captions, reactions, or buttons).                                |

---

## Future Enhancements

- **ViewModel Extraction:** Move playback and scroll management logic from `ContentView` into a testable ViewModel.
- **Dynamic Quality Management:** Implement custom bitrate switching logic for better network adaptability.
- **Analytics and Telemetry:** Track playback completion, buffering duration, and engagement metrics.
- **Offline Support:** Cache recently watched videos for replay without network access.

---

## Conclusion

This architecture prioritizes **performance**, **simplicity**, and **maintainability**.  
By reusing players, preloading intelligently, and leveraging SwiftUI's declarative animation model, the app achieves a fluid short-video browsing experience with minimal resource overhead.
