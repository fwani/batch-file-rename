//
//  RenameOperationResult.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Error types for file rename operations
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
        switch self {
        case .permissionDenied(let path):
            return String(localized: "error.permissionDenied")
        case .diskFull:
            return String(localized: "error.diskFull")
        case .fileInUse(let path):
            return String(format: String(localized: "error.fileInUse"), URL(fileURLWithPath: path).lastPathComponent)
        case .invalidFilename(let filename):
            return String(format: String(localized: "error.invalidFilename"), filename)
        case .sourceFileNotFound(let path):
            return String(format: String(localized: "error.sourceFileNotFound"), URL(fileURLWithPath: path).lastPathComponent)
        case .targetPathExists(let path):
            return String(format: String(localized: "error.targetPathExists"), URL(fileURLWithPath: path).lastPathComponent)
        case .operationCancelled:
            return String(localized: "error.operationCancelled")
        case .unknownError(let underlying):
            if let error = underlying as? Error {
                return String(format: String(localized: "error.unknown"), error.localizedDescription)
            } else {
                return String(format: String(localized: "error.unknown"), String(describing: underlying))
            }
        }
    }
}

/// Represents a failed rename item
struct FailedRenameItem: Identifiable {
    let id: UUID
    let fileItem: FileItem
    let errorReason: String
    let errorCode: FileRenameError
    
    init(id: UUID = UUID(), fileItem: FileItem, errorReason: String, errorCode: FileRenameError) {
        self.id = id
        self.fileItem = fileItem
        self.errorReason = errorReason
        self.errorCode = errorCode
    }
}

/// Outcome of a file rename operation
struct RenameOperationResult: Identifiable {
    let id: UUID
    let totalFiles: Int
    var successCount: Int
    var failureCount: Int
    var failedItems: [FailedRenameItem]
    let completedAt: Date
    
    init(id: UUID = UUID(), totalFiles: Int) {
        self.id = id
        self.totalFiles = totalFiles
        self.successCount = 0
        self.failureCount = 0
        self.failedItems = []
        self.completedAt = Date()
    }
    
    mutating func addSuccess() {
        successCount += 1
    }
    
    mutating func addFailure(fileItem: FileItem, error: FileRenameError) {
        failureCount += 1
        failedItems.append(FailedRenameItem(
            fileItem: fileItem,
            errorReason: error.localizedDescription,
            errorCode: error
        ))
    }
}
