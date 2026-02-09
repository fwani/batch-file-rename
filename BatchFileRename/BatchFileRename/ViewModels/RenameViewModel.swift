//
//  RenameViewModel.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import Foundation
import SwiftUI
import Combine
import AppKit

/// ViewModel coordinating file list management, rename rules, preview generation, and rename operations
@MainActor
class RenameViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var fileItems: [FileItem] = []
    @Published var renameRule: RenameRule = RenameRule()
    @Published var previewResults: [PreviewResult] = []
    @Published var operationResult: RenameOperationResult?
    @Published var isProcessing: Bool = false
    @Published var sortOption: FileSortOption = .custom
    @Published var showingPermissionAlert: Bool = false
    @Published var renameProgress: Double = 0.0 // 0.0 to 1.0
    
    // MARK: - Services
    
    private let filenameValidator = FilenameValidator()
    private let conflictDetector = ConflictDetector()
    private var cancellables = Set<AnyCancellable>()
    
    // Track security-scoped resource access for sandboxed apps
    private var securityScopedAccess: [UUID: Bool] = [:]
    
    // MARK: - Initialization
    
    init() {
        setupPreviewObserver()
    }
    
    // MARK: - Helper Methods
    
    /// Update display order indices for file items
    private func updateDisplayOrderIndices() {
        fileItems = fileItems.enumerated().map { index, item in
            var updatedItem = item
            updatedItem.displayOrderIndex = index
            return updatedItem
        }
    }
    
    /// Stop accessing security-scoped resource for a file item
    /// - Parameter fileItem: FileItem to stop accessing
    private func stopAccessingSecurityScopedResource(for fileItem: FileItem) {
        if securityScopedAccess[fileItem.id] == true {
            fileItem.originalPath.stopAccessingSecurityScopedResource()
            securityScopedAccess.removeValue(forKey: fileItem.id)
        }
    }
    
    /// Stop accessing security-scoped resources for multiple file items
    /// - Parameter fileItems: Array of FileItems to stop accessing
    private func stopAccessingSecurityScopedResources(for fileItems: [FileItem]) {
        for item in fileItems {
            if securityScopedAccess[item.id] == true {
                item.originalPath.stopAccessingSecurityScopedResource()
            }
        }
        // Remove all entries from securityScopedAccess for the given items
        let itemIds = Set(fileItems.map { $0.id })
        securityScopedAccess = securityScopedAccess.filter { !itemIds.contains($0.key) }
    }
    
    /// Create a PreviewResult for a file item at a given index
    /// - Parameters:
    ///   - fileItem: FileItem to create preview for
    ///   - index: Index of the file item
    ///   - renameRule: RenameRule to use for generating filename
    ///   - validator: FilenameValidator to use for validation
    /// - Returns: PreviewResult for the file item
    private static func createPreviewResult(
        for fileItem: FileItem,
        at index: Int,
        with renameRule: RenameRule,
        validator: FilenameValidator
    ) -> PreviewResult {
        let newName = renameRule.generateFilename(
            for: index,
            originalExtension: fileItem.extension
        )
        
        // Validate filename
        let validation = validator.validate(filename: newName)
        let status: PreviewStatus = validation.isValid ? .ok : .invalid
        let reason = validation.isValid ? nil : validation.errorMessage
        
        return PreviewResult(
            fileItemId: fileItem.id,
            originalName: fileItem.originalFilename,
            newName: newName,
            status: status,
            conflictReason: reason
        )
    }
    
    /// Check if an error is a permission error
    /// - Parameter error: Error to check
    /// - Returns: true if the error is a permission error
    private func isPermissionError(_ error: Error) -> Bool {
        if let nsError = error as NSError? {
            if nsError.code == NSFileReadNoPermissionError || nsError.code == NSFileWriteNoPermissionError {
                return true
            }
            let errorDesc = error.localizedDescription.lowercased()
            if errorDesc.contains("permission") || errorDesc.contains("권한") {
                return true
            }
        }
        return false
    }
    
    /// Check if a FileRenameError is a permission error
    /// - Parameter error: FileRenameError to check
    /// - Returns: true if the error is a permission error
    private func isPermissionError(_ error: FileRenameError) -> Bool {
        if case .permissionDenied = error {
            return true
        }
        return false
    }
    
    // MARK: - File Management
    
    /// Sort file list by selected option
    func sortFiles(by option: FileSortOption) {
        sortOption = option
        
        var sortedItems: [FileItem]
        switch option {
        case .nameAscending:
            sortedItems = fileItems.sorted { $0.originalFilename.localizedCompare($1.originalFilename) == .orderedAscending }
        case .nameDescending:
            sortedItems = fileItems.sorted { $0.originalFilename.localizedCompare($1.originalFilename) == .orderedDescending }
        case .creationDate:
            sortedItems = fileItems.sorted {
                let date1 = $0.creationDate ?? Date.distantPast
                let date2 = $1.creationDate ?? Date.distantPast
                return date1 < date2
            }
        case .modificationDate:
            sortedItems = fileItems.sorted {
                let date1 = $0.modificationDate ?? Date.distantPast
                let date2 = $1.modificationDate ?? Date.distantPast
                return date1 < date2
            }
        case .custom:
            sortedItems = fileItems.sorted { $0.displayOrderIndex < $1.displayOrderIndex }
        }
        
        // Update display order indices after sorting
        fileItems = sortedItems
        updateDisplayOrderIndices()
        
        generatePreview()
    }
    
    /// Reorder files via drag and drop
    func moveFiles(from source: IndexSet, to destination: Int) {
        fileItems.move(fromOffsets: source, toOffset: destination)
        updateDisplayOrderIndices()
        sortOption = .custom
        generatePreview()
    }
    
    /// Add files to the list via file selection dialog
    func addFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.canDownloadUbiquitousContents = true
        panel.canResolveUbiquitousConflicts = true
        
        guard panel.runModal() == .OK else { return }
        
        // NSOpenPanel을 통해 선택한 파일들은 자동으로 보안 범위 접근 권한이 부여됩니다
        // 하지만 명시적으로 접근을 시작해야 할 수도 있습니다
        addFiles(from: panel.urls)
    }
    
    /// Add files from URLs (for drag-and-drop)
    func addFiles(from urls: [URL]) {
        for url in urls {
            // Start accessing security-scoped resource for sandboxed apps
            // This is required for files accessed via drag-and-drop
            // Keep access until rename is complete
            let accessing = url.startAccessingSecurityScopedResource()
            
            // Try to access the file to check permissions
            var isDirectory: ObjCBool = false
            let fileExists = FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
            
            // If file doesn't exist or is a directory, skip
            guard fileExists, !isDirectory.boolValue else {
                // Stop accessing if it's a directory or doesn't exist
                if accessing {
                    url.stopAccessingSecurityScopedResource()
                }
                continue
            }
            
            // Try to read file attributes to verify access
            var canAccess = false
            do {
                _ = try FileManager.default.attributesOfItem(atPath: url.path)
                canAccess = true
            } catch {
                // File exists but we can't access it - likely a permission issue
                print("⚠️ Cannot access file: \(url.path)")
                print("   Error: \(error.localizedDescription)")
                
                // Stop accessing if we can't access the file
                if accessing {
                    url.stopAccessingSecurityScopedResource()
                }
                
                // Show permission alert if this is a permission error
                if isPermissionError(error) {
                    showingPermissionAlert = true
                }
                continue
            }
            
            // Normalize URL for comparison (handles symlinks, relative paths, etc.)
            let normalizedURL = url.standardizedFileURL.resolvingSymlinksInPath()
            
            // Check for duplicates by comparing normalized paths
            let isDuplicate = fileItems.contains { existingItem in
                let existingNormalizedURL = existingItem.originalPath.standardizedFileURL.resolvingSymlinksInPath()
                return existingNormalizedURL.path == normalizedURL.path
            }
            
            // Skip if file is already in the list
            guard !isDuplicate else {
                // Stop accessing if duplicate
                if accessing {
                    url.stopAccessingSecurityScopedResource()
                }
                continue
            }
            
            do {
                let fileItem = try FileItem.from(url: url)
                var newItem = fileItem
                newItem.displayOrderIndex = fileItems.count
                fileItems.append(newItem)
                
                // Store security-scoped access state
                if accessing {
                    securityScopedAccess[newItem.id] = true
                }
            } catch {
                // Stop accessing if file can't be processed
                if accessing {
                    url.stopAccessingSecurityScopedResource()
                }
                print("⚠️ Failed to create FileItem for: \(url.path)")
                print("   Error: \(error.localizedDescription)")
                continue
            }
        }
        
        generatePreview()
    }
    
    /// Remove file from list
    func removeFile(_ fileItem: FileItem) {
        // Stop accessing security-scoped resource when removing file
        stopAccessingSecurityScopedResource(for: fileItem)
        
        fileItems.removeAll { $0.id == fileItem.id }
        updateDisplayOrderIndices()
        generatePreview()
    }
    
    // MARK: - Preview Generation
    
    /// Setup observer for real-time preview updates
    private func setupPreviewObserver() {
        $renameRule
            .debounce(for: 0.1, scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.generatePreview()
            }
            .store(in: &cancellables)
        
        $fileItems
            .sink { [weak self] _ in
                self?.generatePreview()
            }
            .store(in: &cancellables)
    }
    
    /// Generate preview results based on current file items and rename rule
    func generatePreview() {
        // Handle empty file list edge case
        guard !fileItems.isEmpty else {
            previewResults = []
            return
        }
        
        // For large file lists (1000+), generate preview in background to maintain UI responsiveness
        if fileItems.count > 1000 {
            // Capture values before Task.detached
            let items = fileItems
            let rule = renameRule
            // Create new instances of stateless services to avoid MainActor isolation issues
            let validator = FilenameValidator()
            let detector = ConflictDetector()
            
            Task {
                let results = await Task.detached(priority: .userInitiated) {
                    var previewResults: [PreviewResult] = []
                    
                    for (index, fileItem) in items.enumerated() {
                        let result = await RenameViewModel.createPreviewResult(
                            for: fileItem,
                            at: index,
                            with: rule,
                            validator: validator
                        )
                        previewResults.append(result)
                    }
                    
                    // Detect conflicts
                    return await detector.detectConflicts(previewResults, fileItems: items)
                }.value
                
                await MainActor.run {
                    // 현재 fileItems가 비어있거나, 캡처한 items와 다르면 무시
                    if self.fileItems.isEmpty ||
                       Set(self.fileItems.map { $0.id }) != Set(items.map { $0.id }) {
                        return
                    }
                    self.previewResults = results
                }
            }
            return
        }
        
        // For smaller lists, generate synchronously for immediate feedback
        var results: [PreviewResult] = []
        
        // Capture fileItems before async conflict detection
        let capturedFileItems = fileItems
        
        for (index, fileItem) in fileItems.enumerated() {
            let result = Self.createPreviewResult(
                for: fileItem,
                at: index,
                with: renameRule,
                validator: filenameValidator
            )
            results.append(result)
        }
        
        // Detect conflicts asynchronously
        Task {
            let updatedResults = await conflictDetector.detectConflicts(results, fileItems: capturedFileItems)
            await MainActor.run {
                // 현재 fileItems가 비어있거나, 캡처한 fileItems와 다르면 무시
                if self.fileItems.isEmpty ||
                   Set(self.fileItems.map { $0.id }) != Set(capturedFileItems.map { $0.id }) {
                    return
                }
                self.previewResults = updatedResults
            }
        }
        
        // Set initial results (conflicts will be updated asynchronously)
        previewResults = results
    }
    
    
    // MARK: - Rename Operations
    
    /// Check if apply button should be enabled
    var canApply: Bool {
        !fileItems.isEmpty && 
        !previewResults.contains { $0.status != .ok } &&
        !isProcessing
    }
    
    /// Apply rename operations
    func applyRename() async {
        guard canApply else { return }
        
        isProcessing = true
        defer { isProcessing = false }
        
        // Execute rename in background task (capture values before Task.detached)
        let items = fileItems
        let rule = renameRule
        let fileRenamer = FileRenamer()
        
        // Reset progress
        renameProgress = 0.0
        
        let result = await Task.detached(priority: .userInitiated) {
            return await fileRenamer.renameBatch(
                fileItems: items,
                renameRule: rule,
                progressCallback: { progress in
                    Task { @MainActor in
                        self.renameProgress = progress
                    }
                }
            )
        }.value
        
        // Ensure progress is 100% when complete
        renameProgress = 1.0
        
        operationResult = result
        
        // Check for permission denied errors and show alert if needed
        if result.failureCount > 0 {
            let hasPermissionError = result.failedItems.contains { failedItem in
                isPermissionError(failedItem.errorCode)
            }
            
            if hasPermissionError {
                showingPermissionAlert = true
            }
        }
        
        // Remove successfully renamed files from the list (they've been renamed, can't apply again)
        // Keep only failed items in the list for potential retry
        if result.successCount > 0 {
            let failedItemIds = Set(result.failedItems.map { $0.fileItem.id })
            let removedItems = fileItems.filter { !failedItemIds.contains($0.id) }
            
            // Stop accessing security-scoped resources for removed items
            stopAccessingSecurityScopedResources(for: removedItems)
            
            fileItems.removeAll { !failedItemIds.contains($0.id) } // Remove all items except failed ones
            
            // Update display order indices for remaining items
            updateDisplayOrderIndices()
        } else if result.failureCount == 0 {
            // All files renamed successfully - clear the file list
            // Stop accessing all security-scoped resources
            stopAccessingSecurityScopedResources(for: fileItems)
            
            fileItems.removeAll()
            previewResults.removeAll()
        }
        
        // Regenerate preview if there are remaining files
        if !fileItems.isEmpty {
            generatePreview()
        } else {
            // No files left, clear preview
            previewResults.removeAll()
        }
    }
    
    /// Show permission alert directing users to System Settings
    func showPermissionAlert() {
        showingPermissionAlert = true
    }
}
