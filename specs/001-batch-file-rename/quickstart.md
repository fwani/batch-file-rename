# Quick Start Guide: Batch File Rename Tool

**Date**: 2026-01-11  
**Feature**: Batch File Rename Tool

## Project Setup

### Prerequisites

- macOS 13+ (Ventura or later)
- Xcode 15+ with Swift 5.9+
- SwiftUI framework (included with macOS SDK)

### Initial Project Structure

```bash
# Create Xcode project (macOS App template)
# Project name: BatchFileRename
# Interface: SwiftUI
# Language: Swift
```

### Project Structure

```
BatchFileRename/
├── BatchFileRename/
│   ├── App/
│   │   └── BatchFileRenameApp.swift
│   ├── Models/
│   │   ├── FileItem.swift
│   │   ├── RenameRule.swift
│   │   ├── PreviewResult.swift
│   │   └── RenameOperationResult.swift
│   ├── Services/
│   │   ├── FileRenamer.swift
│   │   ├── FilenameValidator.swift
│   │   └── ConflictDetector.swift
│   ├── Views/
│   │   ├── ContentView.swift
│   │   ├── FileListView.swift
│   │   ├── RuleSettingsView.swift
│   │   ├── PreviewView.swift
│   │   └── ResultView.swift
│   └── ViewModels/
│       └── RenameViewModel.swift
│
└── BatchFileRenameTests/
    ├── FileRenamerTests.swift
    ├── FilenameValidatorTests.swift
    ├── ConflictDetectorTests.swift
    └── RenameViewModelTests.swift
```

## Development Workflow

### 1. Start with Models

Create the core data models first:

1. **FileItem.swift** - File representation
2. **RenameRule.swift** - Rename configuration
3. **PreviewResult.swift** - Preview with validation status
4. **RenameOperationResult.swift** - Operation outcome

### 2. Implement Services

Build services with testable interfaces:

1. **FilenameValidator.swift** - Filename validation logic (no dependencies, easy to test)
2. **ConflictDetector.swift** - Conflict detection (depends on FileManager, mock for tests)
3. **FileRenamer.swift** - File rename operations (depends on FileManager, mock for tests)

### 3. Create ViewModel

**RenameViewModel.swift** - ObservableObject that coordinates:
- File list management
- Rename rule configuration
- Preview generation
- Rename operation execution

Uses Combine for reactive updates.

### 4. Build Views

Create SwiftUI views in dependency order:

1. **RuleSettingsView.swift** - Rule configuration UI
2. **FileListView.swift** - File list with drag-and-drop
3. **PreviewView.swift** - Preview table
4. **ResultView.swift** - Operation results
5. **ContentView.swift** - Main layout combining all views

### 5. Wire Up App

**BatchFileRenameApp.swift** - App entry point, sets up ContentView with ViewModel

## Key Implementation Notes

### File Drag-and-Drop

```swift
// Use onDrop modifier
.onDrop(of: [.fileURL], isTargeted: nil) { providers in
    // Handle file URLs from providers
}
```

### Background Tasks

```swift
// Use Task.detached for file operations
Task.detached(priority: .userInitiated) {
    // Perform file rename operations
    // Update UI state via @MainActor
}
```

### Real-time Preview

```swift
// Use Combine to observe rule changes
$renameRule
    .debounce(for: 0.1, scheduler: RunLoop.main)
    .sink { rule in
        // Regenerate preview
    }
```

### 2-Pass Rename

```swift
// Pass 1: Rename to temporary names
for fileItem in fileItems {
    let tempName = "\(originalName).tmp_rename_\(UUID().uuidString)"
    try FileManager.default.moveItem(at: sourceURL, to: tempURL)
}

// Pass 2: Rename to final names
for (fileItem, tempURL) in zip(fileItems, tempURLs) {
    try FileManager.default.moveItem(at: tempURL, to: finalURL)
}
```

## Testing Strategy

### Unit Tests (XCTest)

- **FilenameValidatorTests**: Test all validation rules
- **ConflictDetectorTests**: Test conflict detection logic (mock FileManager)
- **FileRenamerTests**: Test rename operations (mock FileManager, use temp directories)
- **RenameViewModelTests**: Test view model logic (mock services)

### UI Tests (XCUITest)

- File drag-and-drop flow
- File selection via button
- Rule configuration and preview updates
- Rename operation execution
- Error handling and result display

## Common Pitfalls

1. **UI Blocking**: Always use background tasks for file operations (Task.detached)
2. **File Conflicts**: Use 2-pass rename to prevent cross-rename conflicts
3. **Preview Performance**: Debounce text input changes to avoid excessive recalculation
4. **Error Handling**: Collect all errors during batch operations, don't fail fast
5. **Filesystem Permissions**: Handle permission errors gracefully with user-friendly messages

## Next Steps

1. Review [spec.md](./spec.md) for detailed requirements
2. Review [research.md](./research.md) for implementation decisions
3. Review [data-model.md](./data-model.md) for entity definitions
4. Review [contracts/](./contracts/) for service interfaces
5. Start implementation with models and services (test-driven)
