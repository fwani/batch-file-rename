# Research: Batch File Rename Tool

**Date**: 2026-01-11  
**Feature**: Batch File Rename Tool  
**Spec**: [spec.md](./spec.md)

## Research Decisions

### Decision 1: SwiftUI File Drag-and-Drop Implementation

**Decision**: Use SwiftUI's `onDrop` modifier with `NSItemProvider` for file drag-and-drop, combined with `NSOpenPanel` for file selection button.

**Rationale**:
- SwiftUI's `onDrop` modifier provides native drag-and-drop support for files
- `NSItemProvider` allows access to file URLs from dropped items
- `NSOpenPanel` is the standard macOS file selection dialog, required by spec (FR-001, FR-019)
- Both approaches return `URL` objects that can be uniformly processed

**Alternatives considered**:
- AppKit-based `NSView` with drag-and-drop delegates: Rejected - adds complexity, SwiftUI provides sufficient functionality
- Third-party drag-and-drop libraries: Rejected - unnecessary dependency for standard functionality

**Implementation notes**:
- Use `onDrop(of: [.fileURL])` modifier on container view
- Handle both single and multiple file drops
- Validate dropped URLs are file URLs (not directories, unless needed)

---

### Decision 2: Background Task Processing for File Rename Operations

**Decision**: Use `Task.detached(priority: .userInitiated)` for file rename operations to prevent UI blocking.

**Rationale**:
- `Task.detached` runs on background thread, keeping UI responsive (FR-017, FR-018)
- `.userInitiated` priority ensures rename operations complete promptly while maintaining UI responsiveness
- Swift Concurrency (async/await) integrates well with SwiftUI's `@State` and `@Published` properties
- Allows progress reporting via `@Published` properties observed by UI

**Alternatives considered**:
- `DispatchQueue.global()`: Rejected - older concurrency model, async/await is more modern and integrates better with SwiftUI
- OperationQueue: Rejected - more complex, async/await is simpler for this use case
- Synchronous file operations: Rejected - violates FR-017 (UI must not freeze)

**Implementation notes**:
- Wrap file rename loop in `Task.detached`
- Update UI state via `@MainActor` annotations or `MainActor.run`
- Consider progress reporting for large batches (future enhancement)

---

### Decision 3: 2-Pass File Rename Safety Pattern

**Decision**: Implement 2-pass rename: first pass renames all files to temporary names (with unique suffix like `.tmp_rename`), second pass renames to final names.

**Rationale**:
- Prevents cross-rename conflicts (e.g., A→B and B→A would conflict in single pass) (FR-013)
- Ensures no file is lost if operation is interrupted after first pass (files have recognizable temporary names)
- Standard pattern for safe batch rename operations
- Spec explicitly requires 2-pass approach

**Alternatives considered**:
- Single-pass rename: Rejected - violates FR-013 and creates conflict risk
- Transaction-based approach with rollback: Rejected - file system doesn't support transactions, overkill for MVP (per Out of Scope)

**Implementation notes**:
- Generate unique temporary suffix (e.g., UUID or timestamp-based)
- First pass: `file.old → file.old.tmp_rename_{uuid}`
- Second pass: `file.old.tmp_rename_{uuid} → file.new`
- If second pass fails, files remain with `.tmp_rename` suffix (user can manually clean up or app can detect and offer cleanup)

---

### Decision 4: SwiftUI Layout for Split View

**Decision**: Use `HSplitView` or `VSplitView` (or `NavigationSplitView` for three-panel layout) for main window layout with file list, rule settings, and preview.

**Rationale**:
- Spec indicates split view layout (PRD section 2.1: "SplitView 또는 2열 Grid")
- SwiftUI provides native split view components
- `HSplitView`/`VSplitView` allow resizable panels
- Can combine with `VStack` for three-panel layout (file list + rules on left/right, preview at bottom)

**Alternatives considered**:
- Custom layout with `GeometryReader`: Rejected - unnecessary complexity, native split views are sufficient
- `NavigationSplitView`: Considered - good for three-column layout but may be overkill for single-window app
- Grid layout: Considered - spec mentions "2열 Grid" as alternative, but split view provides better UX with resizable panels

**Implementation notes**:
- Use `HSplitView` for horizontal split (file list left, rules right)
- Use `VStack` to add preview panel below
- Consider `NavigationSplitView` if three-column layout is preferred (file list | rules | preview)

---

### Decision 5: macOS Filename Validation

**Decision**: Validate filenames against macOS restrictions: no `/` character, no null bytes, no empty strings, length within filesystem limits (255 bytes for HFS+, 1024 bytes for APFS).

**Rationale**:
- Spec requires validation against macOS filename restrictions (FR-009)
- Invalid characters cause file system errors
- Empty strings are not valid filenames
- Length validation prevents filesystem errors

**Alternatives considered**:
- Only validate `/` character: Rejected - insufficient, other invalid characters exist (null bytes, control characters)
- Full Unicode normalization: Considered but deferred - MVP scope focuses on basic validation (per Out of Scope: no regex/advanced patterns)

**Implementation notes**:
- Check for `/` character (primary invalid character)
- Check for empty strings
- Check length (use 255 bytes as safe default, APFS supports longer but HFS+ is 255)
- Consider using `FileManager`'s file system capabilities to detect maximum filename length at runtime (future enhancement)

**Validation rules**:
- Filename must not be empty
- Filename must not contain `/` character
- Filename length must be <= 255 bytes (UTF-8 encoded)
- Additional validation: check for null bytes (rare but possible)

---

### Decision 6: Real-time Preview Updates

**Decision**: Use Combine framework with `@Published` properties in ViewModel to trigger preview recalculation when rename rules change.

**Rationale**:
- Spec requires real-time preview updates (FR-008, SC-005: updates within 0.5 seconds)
- Combine integrates naturally with SwiftUI
- `@Published` properties automatically trigger view updates
- Can debounce rapid changes if needed (e.g., text input)

**Alternatives considered**:
- Manual notification via `NotificationCenter`: Rejected - more verbose, Combine is more SwiftUI-idiomatic
- Timer-based polling: Rejected - inefficient, reactive approach is better

**Implementation notes**:
- ViewModel with `@Published var renameRule: RenameRule`
- ViewModel with `@Published var previewResults: [PreviewResult]`
- Observer pattern: when `renameRule` changes, recalculate `previewResults`
- Consider debouncing for text input fields (e.g., prefix input)

---

### Decision 7: File List Sorting and Reordering

**Decision**: Use `Array` with custom sort comparators for programmatic sorting, and SwiftUI's `onMove` modifier for drag-and-drop reordering.

**Rationale**:
- Spec requires sorting by name, creation date, modification date (FR-015)
- Spec requires drag-and-drop reordering (FR-016)
- SwiftUI's `onMove` modifier provides native list reordering
- Custom sort comparators are straightforward to implement

**Alternatives considered**:
- Third-party sortable list libraries: Rejected - SwiftUI's `onMove` is sufficient
- Manual drag gesture handling: Rejected - more complex, `onMove` is standard

**Implementation notes**:
- Store file items in `@Published var fileItems: [FileItem]`
- Implement sort comparators for each sort type (name asc/desc, creation date, modification date)
- Use `onMove` modifier on `List` or `ForEach` for drag-and-drop reordering
- Update `displayOrderIndex` in FileItem when reordered

---

### Decision 8: Conflict Detection Strategy

**Decision**: Detect conflicts in two stages: (1) batch-internal conflicts (duplicate target names within the rename operation), (2) filesystem conflicts (target name already exists in same directory).

**Rationale**:
- Spec requires both types of conflict detection (FR-010, FR-011)
- Batch-internal conflicts can be detected without filesystem access (faster)
- Filesystem conflicts require checking each target path
- Both checks needed before allowing rename operation (FR-012)

**Alternatives considered**:
- Only check filesystem conflicts: Rejected - batch-internal conflicts must be caught first (faster, no I/O)
- Only check batch-internal conflicts: Rejected - filesystem conflicts must also be detected (FR-011)

**Implementation notes**:
- Stage 1: Build set of target filenames, detect duplicates → mark as Conflict
- Stage 2: For each target filename, check if file exists at target path using `FileManager.fileExists(atPath:)` → mark as Conflict
- Run both checks when preview is generated
- Disable "Apply" button if any conflicts detected (FR-012)

---

### Decision 9: Error Handling for File Operations

**Decision**: Use Swift's error handling (`throws/try/catch`) for file operations, with structured error types to provide user-friendly error messages.

**Rationale**:
- File operations can fail (permissions, disk errors, etc.)
- Structured errors allow specific error messages for users (FR-014: failure reasons)
- Swift error handling is idiomatic and type-safe
- Can distinguish between different failure types (permission denied, disk full, file in use, etc.)

**Alternatives considered**:
- Optional return values: Rejected - doesn't provide error details
- Result types: Considered - good alternative, but `throws` is more idiomatic for file operations in Swift

**Implementation notes**:
- Define custom error enum: `FileRenameError` with cases (permissionDenied, diskFull, fileInUse, invalidFilename, etc.)
- Wrap `FileManager.moveItem` calls in `do-catch`
- Collect errors during batch operation, continue with remaining files
- Display user-friendly alert/notification when permission is denied, directing users to System Settings/Security & Privacy (FR-020)
- Report all errors to user with specific reasons (FR-014)

---

### Decision 10: Testing Strategy

**Decision**: Use XCTest for unit tests (rename logic, validation, conflict detection) and XCUITest for UI integration tests (user flows).

**Rationale**:
- XCTest is standard for Swift/macOS projects
- Unit tests for business logic (rename rules, validation, conflict detection)
- XCUITest for end-to-end user flows (add files, set rules, preview, apply)
- Supports test-driven development approach

**Alternatives considered**:
- Only unit tests: Rejected - UI flows need integration testing
- Only UI tests: Rejected - business logic benefits from fast unit tests
- Third-party testing frameworks: Rejected - XCTest/XCUITest are sufficient and standard

**Implementation notes**:
- Unit tests: FileRenamer, FilenameValidator, ConflictDetector, RenameRule logic
- UI tests: File drag-and-drop, rule setting, preview updates, rename operation
- Use test fixtures (temporary files) for file operation tests
- Mock FileManager for unit tests to avoid filesystem dependencies
