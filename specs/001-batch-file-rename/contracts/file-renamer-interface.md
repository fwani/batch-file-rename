# File Renamer Service Interface

**Date**: 2026-01-11  
**Feature**: Batch File Rename Tool  
**Service**: FileRenamer

## Overview

Service responsible for performing file rename operations using a safe 2-pass approach. Handles individual file renames and batch operations.

## Interface

### Swift Protocol

```swift
protocol FileRenamerProtocol {
    /// Rename a single file using 2-pass approach
    /// - Parameters:
    ///   - sourceURL: Original file URL
    ///   - targetFilename: New filename (without path, extension included if preserved)
    ///   - preserveExtension: Whether to preserve original extension
    /// - Returns: New file URL after rename
    /// - Throws: FileRenameError if rename fails
    func renameFile(
        sourceURL: URL,
        targetFilename: String,
        preserveExtension: Bool
    ) async throws -> URL
    
    /// Rename multiple files in batch using 2-pass approach
    /// - Parameters:
    ///   - fileItems: Array of FileItem objects to rename
    ///   - renameRule: Rule configuration for generating filenames
    ///   - progressCallback: Optional callback for progress updates (0.0 to 1.0)
    /// - Returns: RenameOperationResult with success/failure statistics
    func renameBatch(
        fileItems: [FileItem],
        renameRule: RenameRule,
        progressCallback: ((Double) -> Void)?
    ) async -> RenameOperationResult
}
```

## Error Types

```swift
enum FileRenameError: Error, LocalizedError {
    case permissionDenied(path: String)
    case diskFull
    case fileInUse(path: String)
    case invalidFilename(filename: String)
    case sourceFileNotFound(path: String)
    case targetPathExists(path: String)
    case operationCancelled
    case unknownError(underlying: Error)
    
    var errorDescription: String? {
        // Human-readable error messages
    }
}
```

## Implementation Requirements

- All file operations must be performed on background thread (not blocking UI)
- 2-pass rename approach: temporary names first, then final names
- Errors should be caught and collected, operation continues with remaining files
- Progress callback should be called on main thread for UI updates
- Temporary files should use unique suffix (e.g., `.tmp_rename_{UUID}`)

## Testing Contract

- Unit tests should use mock FileManager to avoid filesystem operations
- Test fixtures should use temporary directories created in test setup
- All error cases should be tested (permission denied, disk full, etc.)
- 2-pass rename logic must be verified (no conflicts during rename)
