//
//  RenameRule.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Separator option for rename rules
enum SeparatorOption: String, Codable, CaseIterable {
    case none = "none"
    case underscore = "_"
    case hyphen = "-"
    case space = " "
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .none: return String(localized: "separator.none")
        case .underscore: return String(localized: "separator.underscore")
        case .hyphen: return String(localized: "separator.hyphen")
        case .space: return String(localized: "separator.space")
        case .custom: return String(localized: "separator.custom")
        }
    }
    
    var separatorString: String {
        switch self {
        case .none: return ""
        case .underscore: return "_"
        case .hyphen: return "-"
        case .space: return " "
        case .custom: return "" // RenameRule에서 customSeparator 사용
        }
    }
}

/// Configuration for generating new filenames based on a pattern
struct RenameRule: Codable {
    var prefix: String
    var startNumber: Int
    var stepValue: Int
    var paddingWidth: Int
    var separator: SeparatorOption
    var customSeparator: String
    var preserveExtension: Bool
    
    var separatorString: String {
        if separator == .custom {
            return customSeparator
        }
        return separator.separatorString
    }
    
    init(
        prefix: String = "",
        startNumber: Int = 1,
        stepValue: Int = 1,
        paddingWidth: Int = 3,
        separator: SeparatorOption = .underscore,
        customSeparator: String = "",
        preserveExtension: Bool = true
    ) {
        self.prefix = prefix
        self.startNumber = startNumber
        self.stepValue = stepValue
        self.paddingWidth = paddingWidth
        self.separator = separator
        self.customSeparator = customSeparator
        self.preserveExtension = preserveExtension
    }
    
    /// Generate a new filename for a given index
    /// - Parameters:
    ///   - index: Zero-based index in the file list
    ///   - originalExtension: Original file extension (optional)
    /// - Returns: Generated filename (without path)
    func generateFilename(for index: Int, originalExtension: String?) -> String {
        let number = startNumber + (index * stepValue)
        let numString = String(format: "%0\(paddingWidth)d", number)
        
        var baseName = prefix
        if !prefix.isEmpty && separator != .none {
            baseName += separatorString
        }
        baseName += numString
        
        if preserveExtension, let ext = originalExtension, !ext.isEmpty {
            return "\(baseName).\(ext)"
        }
        
        return baseName
    }
    
    /// Validate rule values
    func validate() -> Bool {
        return stepValue > 0 && paddingWidth > 0
    }
}
