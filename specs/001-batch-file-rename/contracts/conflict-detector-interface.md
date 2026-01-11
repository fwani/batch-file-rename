# Conflict Detector Service Interface

**Date**: 2026-01-11  
**Feature**: Batch File Rename Tool  
**Service**: ConflictDetector

## Overview

Service responsible for detecting filename conflicts within a batch operation and against existing files in the filesystem.

## Interface

### Swift Protocol

```swift
protocol ConflictDetectorProtocol {
    /// Detect conflicts for a batch of preview results
    /// - Parameter previewResults: Array of PreviewResult objects to check
    /// - Returns: Updated array of PreviewResult with conflict status set
    func detectConflicts(_ previewResults: [PreviewResult]) async -> [PreviewResult]
    
    /// Check if a target path already exists in filesystem
    /// - Parameters:
    ///   - targetURL: Full URL of target path to check
    ///   - sourceURL: Original source URL (to ignore if same file)
    /// - Returns: true if file exists at target path (and is not the source file)
    func fileExists(at targetURL: URL, excluding sourceURL: URL?) -> Bool
}
```

## Conflict Types

1. **Batch-Internal Conflict**: Multiple files in the batch would have the same target filename
2. **Filesystem Conflict**: Target filename already exists in the filesystem (same directory)

## Detection Strategy

1. **Stage 1 - Batch-Internal**: 
   - Build dictionary of target filenames → count occurrences
   - Mark all files with duplicate target names as `.conflict` with reason "Duplicate target filename in batch"

2. **Stage 2 - Filesystem**:
   - For each PreviewResult with status `.ok`, check if target path exists
   - If exists and is not the source file, mark as `.conflict` with reason "File already exists at target path"
   - Use FileManager.fileExists(atPath:) for filesystem check

## Implementation Requirements

- Filesystem checks should be performed asynchronously (not blocking UI)
- Batch-internal checks are fast (no I/O) and can be synchronous
- Filesystem checks should exclude the source file (file renaming to same name is allowed)
- Error handling: if filesystem check fails, assume conflict (safer to prevent overwrite)

## Testing Contract

- Unit tests should mock FileManager for filesystem checks
- Test batch-internal conflicts: duplicate target names
- Test filesystem conflicts: existing file at target path
- Test edge case: source file same as target (should not conflict)
- Test error cases: filesystem check failures
