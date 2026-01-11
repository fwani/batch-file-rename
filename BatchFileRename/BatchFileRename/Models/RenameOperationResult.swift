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
            return "파일 접근 권한이 거부되었습니다. System Settings > Privacy & Security에서 폴더 접근 권한을 부여해주세요."
        case .diskFull:
            return "디스크 공간이 부족합니다. 일부 파일을 삭제하거나 다른 위치로 이동해주세요."
        case .fileInUse(let path):
            return "파일이 사용 중입니다: \(URL(fileURLWithPath: path).lastPathComponent). 다른 프로그램에서 파일을 닫고 다시 시도해주세요."
        case .invalidFilename(let filename):
            return "유효하지 않은 파일명입니다: \(filename). 파일명에 특수 문자(/)가 포함되어 있거나 너무 깁니다."
        case .sourceFileNotFound(let path):
            return "원본 파일을 찾을 수 없습니다: \(URL(fileURLWithPath: path).lastPathComponent). 파일이 이동되었거나 삭제되었을 수 있습니다."
        case .targetPathExists(let path):
            return "대상 파일이 이미 존재합니다: \(URL(fileURLWithPath: path).lastPathComponent). 다른 이름을 사용해주세요."
        case .operationCancelled:
            return "작업이 취소되었습니다."
        case .unknownError(let underlying):
            if let error = underlying as? Error {
                return "알 수 없는 오류가 발생했습니다: \(error.localizedDescription)"
            } else {
                return "알 수 없는 오류가 발생했습니다: \(underlying)"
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
