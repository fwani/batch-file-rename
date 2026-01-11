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
        
        guard panel.runModal() == .OK else { return }
        
        addFiles(from: panel.urls)
    }
    
    /// Add files from URLs (for drag-and-drop)
    func addFiles(from urls: [URL]) {
        for url in urls {
            // Skip directories
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
                  !isDirectory.boolValue else { continue }
            
            // Normalize URL for comparison (handles symlinks, relative paths, etc.)
            let normalizedURL = url.standardizedFileURL.resolvingSymlinksInPath()
            
            // Check for duplicates by comparing normalized paths
            let isDuplicate = fileItems.contains { existingItem in
                let existingNormalizedURL = existingItem.originalPath.standardizedFileURL.resolvingSymlinksInPath()
                return existingNormalizedURL.path == normalizedURL.path
            }
            
            // Skip if file is already in the list
            guard !isDuplicate else { continue }
            
            do {
                let fileItem = try FileItem.from(url: url)
                var newItem = fileItem
                newItem.displayOrderIndex = fileItems.count
                fileItems.append(newItem)
            } catch {
                // Skip files that can't be processed
                continue
            }
        }
        
        generatePreview()
    }
    
    /// Remove file from list
    func removeFile(_ fileItem: FileItem) {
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
                        let newName = rule.generateFilename(
                            for: index,
                            originalExtension: fileItem.extension
                        )
                        
                        // Validate filename
                        let validation = validator.validate(filename: newName)
                        let status: PreviewStatus = validation.isValid ? .ok : .invalid
                        let reason = validation.isValid ? nil : validation.errorMessage
                        
                        let result = PreviewResult(
                            fileItemId: fileItem.id,
                            originalName: fileItem.originalFilename,
                            newName: newName,
                            status: status,
                            conflictReason: reason
                        )
                        
                        previewResults.append(result)
                    }
                    
                    // Detect conflicts
                    return await detector.detectConflicts(previewResults, fileItems: items)
                }.value
                
                await MainActor.run {
                    self.previewResults = results
                }
            }
            return
        }
        
        // For smaller lists, generate synchronously for immediate feedback
        var results: [PreviewResult] = []
        
        for (index, fileItem) in fileItems.enumerated() {
            let newName = renameRule.generateFilename(
                for: index,
                originalExtension: fileItem.extension
            )
            
            // Validate filename
            let validation = filenameValidator.validate(filename: newName)
            let status: PreviewStatus = validation.isValid ? .ok : .invalid
            let reason = validation.isValid ? nil : validation.errorMessage
            
            let result = PreviewResult(
                fileItemId: fileItem.id,
                originalName: fileItem.originalFilename,
                newName: newName,
                status: status,
                conflictReason: reason
            )
            
            results.append(result)
        }
        
        // Detect conflicts asynchronously
        Task {
            let updatedResults = await conflictDetector.detectConflicts(results, fileItems: fileItems)
            await MainActor.run {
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
                if case .permissionDenied = failedItem.errorCode {
                    return true
                }
                return false
            }
            
            if hasPermissionError {
                showingPermissionAlert = true
            }
        }
        
        // Remove successfully renamed files from the list (they've been renamed, can't apply again)
        // Keep only failed items in the list for potential retry
        if result.successCount > 0 {
            let failedItemIds = Set(result.failedItems.map { $0.fileItem.id })
            fileItems.removeAll { !failedItemIds.contains($0.id) } // Remove all items except failed ones
            
            // Update display order indices for remaining items
            updateDisplayOrderIndices()
        } else if result.failureCount == 0 {
            // All files renamed successfully - clear the file list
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
