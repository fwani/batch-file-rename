//
//  FileRenamer.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Service for performing file rename operations
struct FileRenamer {
    private let fileManager = FileManager.default
    
    /// Map system errors to FileRenameError with better error messages
    private func mapError(_ error: Error, path: String) -> FileRenameError {
        if let renameError = error as? FileRenameError {
            return renameError
        }
        
        let nsError = error as NSError
        
        // Check for permission errors
        if nsError.code == NSFileReadNoPermissionError || nsError.code == NSFileWriteNoPermissionError {
            return .permissionDenied(path: path)
        }
        
        // Check for disk full errors
        if nsError.domain == NSPOSIXErrorDomain && nsError.code == Int32(ENOSPC) {
            return .diskFull
        }
        
        // Check for file in use errors
        if nsError.code == NSFileReadNoSuchFileError {
            return .sourceFileNotFound(path: path)
        }
        
        // Check if target already exists (shouldn't happen in 2-pass, but just in case)
        if nsError.code == NSFileWriteFileExistsError {
            return .targetPathExists(path: path)
        }
        
        // For permission-related errors from Cocoa error domain
        if nsError.domain == NSCocoaErrorDomain {
            if nsError.code == NSFileReadNoPermissionError || nsError.code == NSFileWriteNoPermissionError {
                return .permissionDenied(path: path)
            }
        }
        
        // Check error message for permission-related keywords (works across all error domains)
        let errorDesc = nsError.localizedDescription.lowercased()
        if errorDesc.contains("permission") || 
           errorDesc.contains("권한") ||
           errorDesc.contains("don't have permission") ||
           errorDesc.contains("cannot access") ||
           errorDesc.contains("could not be moved") ||
           errorDesc.contains("접근") {
            return .permissionDenied(path: path)
        }
        
        // Return unknown error with the original error object
        return .unknownError(underlying: error)
    }
    
    /// Rename a single file (basic implementation, will be enhanced with 2-pass in User Story 3)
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
    ) throws -> URL {
        let directoryURL = sourceURL.deletingLastPathComponent()
        let targetURL = directoryURL.appendingPathComponent(targetFilename)
        
        do {
            try fileManager.moveItem(at: sourceURL, to: targetURL)
            return targetURL
        } catch {
            if let nsError = error as NSError? {
                if nsError.code == NSFileWriteFileExistsError {
                    throw FileRenameError.targetPathExists(path: targetURL.path)
                } else if nsError.code == NSFileReadNoPermissionError || nsError.code == NSFileWriteNoPermissionError {
                    throw FileRenameError.permissionDenied(path: sourceURL.path)
                } else if nsError.domain == NSPOSIXErrorDomain && nsError.code == Int32(ENOSPC) {
                    throw FileRenameError.diskFull
                }
            }
            let mappedError = mapError(error, path: sourceURL.path)
            throw mappedError
        }
    }
    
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
    ) async -> RenameOperationResult {
        var result = RenameOperationResult(totalFiles: fileItems.count)
        
        // Pass 1: Rename to temporary names
        var tempURLs: [(FileItem, URL, Bool)] = [] // (FileItem, tempURL, isSecurityScoped)
        var failedInPass1: [FileItem] = []
        
        for (index, fileItem) in fileItems.enumerated() {
            let sourceURL = fileItem.originalPath
            
            // Start accessing security-scoped resource for sandboxed apps
            let accessing = sourceURL.startAccessingSecurityScopedResource()
            
            let directoryURL = sourceURL.deletingLastPathComponent()
            let tempFilename = sourceURL.lastPathComponent + ".tmp_rename_\(UUID().uuidString)"
            let tempURL = directoryURL.appendingPathComponent(tempFilename)
            
            do {
                try fileManager.moveItem(at: sourceURL, to: tempURL)
                tempURLs.append((fileItem, tempURL, accessing))
            } catch {
                // Stop accessing if we failed
                if accessing {
                    sourceURL.stopAccessingSecurityScopedResource()
                }
                failedInPass1.append(fileItem)
                let renameError = mapError(error, path: sourceURL.path)
                result.addFailure(fileItem: fileItem, error: renameError)
            }
            
            // Report progress (50% after pass 1)
            let progress = Double(index + 1) / Double(fileItems.count) * 0.5
            await MainActor.run {
                progressCallback?(progress)
            }
        }
        
        // Pass 2: Rename from temporary names to final names
        for (index, (fileItem, tempURL, isSecurityScoped)) in tempURLs.enumerated() {
            let finalIndex = fileItems.firstIndex { $0.id == fileItem.id } ?? index
            let newName = renameRule.generateFilename(
                for: finalIndex,
                originalExtension: fileItem.extension
            )
            
            let directoryURL = tempURL.deletingLastPathComponent()
            let finalURL = directoryURL.appendingPathComponent(newName)
            
            do {
                try fileManager.moveItem(at: tempURL, to: finalURL)
                result.addSuccess()
            } catch {
                // Try to restore original name if possible
                let originalURL = fileItem.originalPath
                _ = try? fileManager.moveItem(at: tempURL, to: originalURL)
                
                let renameError = mapError(error, path: finalURL.path)
                result.addFailure(fileItem: fileItem, error: renameError)
            }
            
            // Stop accessing security-scoped resource after rename
            if isSecurityScoped {
                let originalURL = fileItem.originalPath
                originalURL.stopAccessingSecurityScopedResource()
            }
            
            // Report progress (50-100% after pass 2)
            let progress = 0.5 + (Double(index + 1) / Double(tempURLs.count) * 0.5)
            await MainActor.run {
                progressCallback?(progress)
            }
        }
        
        return result
    }
}
