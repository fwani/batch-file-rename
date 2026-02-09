//
//  FilenameValidator.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation

/// Validation result for filename validation
struct ValidationResult {
    let isValid: Bool
    let errorMessage: String?
    
    static func valid() -> ValidationResult {
        return ValidationResult(isValid: true, errorMessage: nil)
    }
    
    static func invalid(_ message: String) -> ValidationResult {
        return ValidationResult(isValid: false, errorMessage: message)
    }
}

/// Service for validating filenames against macOS restrictions
struct FilenameValidator {
    /// Maximum filename length in bytes (default to 255 for HFS+ compatibility)
    private let maxLength: Int
    
    init(maxLength: Int = 255) {
        self.maxLength = maxLength
    }
    
    /// Validate a filename against macOS restrictions
    /// - Parameter filename: Filename to validate (without path, with or without extension)
    /// - Returns: ValidationResult indicating if filename is valid and any error details
    func validate(filename: String) -> ValidationResult {
        // Empty string check
        if filename.isEmpty {
            return .invalid(String(localized: "validation.filenameEmpty"))
        }
        
        // Invalid character check
        if containsInvalidCharacters(filename) {
            return .invalid(String(localized: "validation.filenameInvalidChars"))
        }
        
        // Null byte check
        if filename.contains("\0") {
            return .invalid(String(localized: "validation.filenameNullBytes"))
        }
        
        // Length check (UTF-8 encoded)
        if let utf8Data = filename.data(using: .utf8), utf8Data.count > maxLength {
            return .invalid(String(format: String(localized: "validation.filenameTooLong"), maxLength))
        }
        
        return .valid()
    }
    
    /// Check if filename contains invalid characters
    /// - Parameter filename: Filename to check
    /// - Returns: true if filename contains invalid characters
    func containsInvalidCharacters(_ filename: String) -> Bool {
        return filename.contains("/")
    }
    
    /// Get maximum allowed filename length for current filesystem
    /// - Returns: Maximum filename length in bytes
    func maxFilenameLength() -> Int {
        return maxLength
    }
}
