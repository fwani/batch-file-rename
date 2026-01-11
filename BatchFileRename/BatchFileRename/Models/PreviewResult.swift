//
//  PreviewResult.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Validation status for preview results
enum PreviewStatus: String, Codable {
    case ok = "ok"
    case conflict = "conflict"
    case invalid = "invalid"
}

/// Generated rename preview for a file item
struct PreviewResult: Identifiable {
    let id: UUID
    let fileItemId: UUID
    let originalName: String
    let newName: String
    let status: PreviewStatus
    let conflictReason: String?
    
    init(
        id: UUID = UUID(),
        fileItemId: UUID,
        originalName: String,
        newName: String,
        status: PreviewStatus = .ok,
        conflictReason: String? = nil
    ) {
        self.id = id
        self.fileItemId = fileItemId
        self.originalName = originalName
        self.newName = newName
        self.status = status
        self.conflictReason = conflictReason
    }
}
