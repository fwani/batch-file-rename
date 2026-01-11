# Implementation Plan: Batch File Rename Tool

**Branch**: `001-batch-file-rename` | **Date**: 2026-01-11 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `/specs/001-batch-file-rename/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

A macOS desktop application for batch renaming files with a consistent naming pattern. Users can add files via drag-and-drop or file selection, configure rename rules (prefix, numbering sequence, padding, separator), preview changes with validation, and safely apply renames using a 2-pass approach to prevent conflicts. The application provides user-friendly error handling, including permission denial alerts that guide users to System Settings/Security & Privacy when file access is restricted.

Technical approach: Native macOS app using SwiftUI framework, leveraging Foundation framework for file operations, with background task processing for bulk operations to maintain UI responsiveness.

## Technical Context

**Language/Version**: Swift 5.9+ (compatible with macOS 13+ for SwiftUI features)  
**Primary Dependencies**: SwiftUI, Foundation (FileManager, URL, NSOpenPanel), Combine (for reactive preview updates)  
**Storage**: N/A (no persistent storage; in-memory file list and rules)  
**Testing**: XCTest (unit tests for rename logic and validation), XCUITest (UI tests for user flows)  
**Target Platform**: macOS 13+ (Ventura or later for SwiftUI improvements)  
**Project Type**: Single macOS desktop application  
**Performance Goals**: 
- Handle 1000 files in list without UI freezing (preview updates within 1 second)
- Preview updates within 0.5 seconds when rules change
- Background file rename operations for bulk processing (hundreds to thousands of files)
- 100 files renamed in under 5 minutes total time  
**Constraints**: 
- UI must remain responsive during bulk operations (background tasks)
- 2-pass rename approach required for safety (prevents cross-rename conflicts)
- File access via user-selected files only (NSOpenPanel)
- macOS filename restrictions must be validated
- Permission denied errors must display user-friendly alerts directing users to System Settings/Security & Privacy (FR-020)  
**Scale/Scope**: 
- Support hundreds to thousands of files in a single batch
- Single window application with split view layout
- No external services or APIs required

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Constitution file is not configured with specific principles. No gates defined.

## Project Structure

### Documentation (this feature)

```text
specs/001-batch-file-rename/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```text
BatchFileRename/
├── BatchFileRename/
│   ├── App/
│   │   └── BatchFileRenameApp.swift
│   ├── Models/
│   │   ├── FileItem.swift
│   │   ├── RenameRule.swift
│   │   ├── PreviewResult.swift
│   │   └── RenameOperationResult.swift
│   ├── Services/
│   │   ├── FileRenamer.swift
│   │   ├── FilenameValidator.swift
│   │   └── ConflictDetector.swift
│   ├── Views/
│   │   ├── ContentView.swift
│   │   ├── FileListView.swift
│   │   ├── RuleSettingsView.swift
│   │   ├── PreviewView.swift
│   │   └── ResultView.swift
│   └── ViewModels/
│       └── RenameViewModel.swift
│
└── BatchFileRenameTests/
    ├── FileRenamerTests.swift
    ├── FilenameValidatorTests.swift
    ├── ConflictDetectorTests.swift
    └── RenameViewModelTests.swift
```

**Structure Decision**: Single macOS application project using SwiftUI. Following MVVM pattern with separate Models, Views, ViewModels, and Services layers. Tests in separate test target using XCTest framework.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations identified.
