# Filename Validator Service Interface

**Date**: 2026-01-11  
**Feature**: Batch File Rename Tool  
**Service**: FilenameValidator

## Overview

Service responsible for validating filenames against macOS filesystem restrictions and detecting invalid characters or patterns.

## Interface

### Swift Protocol

```swift
protocol FilenameValidatorProtocol {
    /// Validate a filename against macOS restrictions
    /// - Parameter filename: Filename to validate (without path, with or without extension)
    /// - Returns: ValidationResult indicating if filename is valid and any error details
    func validate(filename: String) -> ValidationResult
    
    /// Check if filename contains invalid characters
    /// - Parameter filename: Filename to check
    /// - Returns: true if filename contains invalid characters
    func containsInvalidCharacters(_ filename: String) -> Bool
    
    /// Get maximum allowed filename length for current filesystem
    /// - Returns: Maximum filename length in bytes (typically 255 for HFS+, 1024 for APFS)
    func maxFilenameLength() -> Int
}
```

## Validation Result

```swift
struct ValidationResult {
    let isValid: Bool
    let errorMessage: String?
    
    static func valid() -> ValidationResult
    static func invalid(_ message: String) -> ValidationResult
}
```

## Validation Rules

1. **Empty String Check**: Filename must not be empty
2. **Invalid Character Check**: Filename must not contain `/` character
3. **Null Byte Check**: Filename must not contain null bytes (`\0`)
4. **Length Check**: Filename length must be <= maxFilenameLength() bytes (UTF-8 encoded)

## Implementation Requirements

- Validation should be fast (no filesystem I/O)
- Error messages should be user-friendly and specific
- Length check should use UTF-8 byte encoding (not character count)
- Consider filesystem type (HFS+ vs APFS) for max length, but default to 255 bytes for compatibility

## Testing Contract

- Unit tests should cover all validation rules
- Test edge cases: empty string, very long strings, Unicode characters, null bytes
- Test with various filesystem max lengths (HFS+ 255, APFS 1024)
