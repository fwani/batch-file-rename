//
//  FileSortOption.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// File list sort option
enum FileSortOption: String, CaseIterable, Identifiable {
    case nameAscending = "name_asc"
    case nameDescending = "name_desc"
    case creationDate = "creation_date"
    case modificationDate = "modification_date"
    case custom = "custom"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .nameAscending: return "Name (A-Z)"
        case .nameDescending: return "Name (Z-A)"
        case .creationDate: return "Creation Date"
        case .modificationDate: return "Modification Date"
        case .custom: return "Custom Order"
        }
    }
}
