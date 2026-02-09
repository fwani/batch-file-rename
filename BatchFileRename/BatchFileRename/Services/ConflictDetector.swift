//
//  ConflictDetector.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Service for detecting filename conflicts
struct ConflictDetector {
    private let fileManager = FileManager.default
    
    /// Detect conflicts for a batch of preview results
    /// - Parameter previewResults: Array of PreviewResult objects to check
    /// - Returns: Updated array of PreviewResult with conflict status set
    func detectConflicts(_ previewResults: [PreviewResult], fileItems: [FileItem]) async -> [PreviewResult] {
        var results = previewResults
        
        // Stage 1: Batch-internal conflicts (duplicate target names within batch)
        var nameCounts: [String: [Int]] = [:]
        for (index, result) in results.enumerated() {
            if result.status == .ok {
                nameCounts[result.newName, default: []].append(index)
            }
        }
        
        // Mark duplicates as conflicts
        for (_, indices) in nameCounts where indices.count > 1 {
            for index in indices {
                if results[index].status == .ok {
                    results[index] = PreviewResult(
                        id: results[index].id,
                        fileItemId: results[index].fileItemId,
                        originalName: results[index].originalName,
                        newName: results[index].newName,
                        status: .conflict,
                        conflictReason: String(localized: "conflict.duplicateInBatch")
                    )
                }
            }
        }
        
        // Stage 2: Filesystem conflicts (check if target path exists)
        for (index, result) in results.enumerated() {
            guard result.status == .ok,
                  index < fileItems.count else { continue }
            
            let fileItem = fileItems[index]
            let sourceURL = fileItem.originalPath
            let directoryURL = sourceURL.deletingLastPathComponent()
            let targetURL = directoryURL.appendingPathComponent(result.newName)
            
            // Check if file exists at target path (and is not the source file)
            if fileManager.fileExists(atPath: targetURL.path) && targetURL != sourceURL {
                results[index] = PreviewResult(
                    id: results[index].id,
                    fileItemId: results[index].fileItemId,
                    originalName: results[index].originalName,
                    newName: results[index].newName,
                    status: .conflict,
                    conflictReason: String(localized: "conflict.fileExists")
                )
            }
        }
        
        return results
    }
    
    /// Check if a target path already exists in filesystem
    /// - Parameters:
    ///   - targetURL: Full URL of target path to check
    ///   - sourceURL: Original source URL (to ignore if same file)
    /// - Returns: true if file exists at target path (and is not the source file)
    func fileExists(at targetURL: URL, excluding sourceURL: URL?) -> Bool {
        guard fileManager.fileExists(atPath: targetURL.path) else { return false }
        return targetURL != sourceURL
    }
}
