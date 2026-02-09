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
        case .nameAscending: return String(localized: "sort.nameAscending")
        case .nameDescending: return String(localized: "sort.nameDescending")
        case .creationDate: return String(localized: "sort.creationDate")
        case .modificationDate: return String(localized: "sort.modificationDate")
        case .custom: return String(localized: "sort.custom")
        }
    }
}
