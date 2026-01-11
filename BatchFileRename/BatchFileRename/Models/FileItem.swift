//
//  FileItem.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Represents a file selected for renaming in the application.
struct FileItem: Identifiable {
    let id: UUID
    let originalPath: URL
    let originalFilename: String
    let `extension`: String?
    let creationDate: Date?
    let modificationDate: Date?
    var displayOrderIndex: Int
    
    init(
        id: UUID = UUID(),
        originalPath: URL,
        originalFilename: String,
        extension: String? = nil,
        creationDate: Date? = nil,
        modificationDate: Date? = nil,
        displayOrderIndex: Int = 0
    ) {
        self.id = id
        self.originalPath = originalPath
        self.originalFilename = originalFilename
        self.extension = `extension`
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.displayOrderIndex = displayOrderIndex
    }
    
    /// Initialize FileItem from a file URL
    static func from(url: URL) throws -> FileItem {
        let resourceValues = try url.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
        
        let filename = url.lastPathComponent
        let pathExtension = url.pathExtension.isEmpty ? nil : url.pathExtension
        
        return FileItem(
            originalPath: url,
            originalFilename: filename,
            extension: pathExtension,
            creationDate: resourceValues.creationDate,
            modificationDate: resourceValues.contentModificationDate
        )
    }
}
