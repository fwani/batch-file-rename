# Tasks: Batch File Rename Tool

**Input**: Design documents from `/specs/001-batch-file-rename/`  
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: Tests are OPTIONAL - not explicitly requested in the feature specification, so test tasks are excluded. Focus on implementation tasks.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **macOS App**: `BatchFileRename/BatchFileRename/` (main app), `BatchFileRename/BatchFileRenameTests/` (tests)
- Paths follow plan.md structure: Models/, Services/, Views/, ViewModels/, App/

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [X] T001 Create Xcode project "BatchFileRename" (macOS App template, SwiftUI, Swift)
- [X] T002 [P] Create project directory structure: App/, Models/, Services/, Views/, ViewModels/ under BatchFileRename/BatchFileRename/
- [X] T003 [P] Create test target BatchFileRenameTests with directory structure
- [X] T004 Configure project settings: macOS 13+ deployment target, Swift 5.9+ language version

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core models and services that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T005 [P] Create FileItem model in BatchFileRename/BatchFileRename/Models/FileItem.swift
- [X] T006 [P] Create RenameRule model in BatchFileRename/BatchFileRename/Models/RenameRule.swift
- [X] T007 [P] Create PreviewResult model in BatchFileRename/BatchFileRename/Models/PreviewResult.swift
- [X] T008 [P] Create RenameOperationResult model in BatchFileRename/BatchFileRename/Models/RenameOperationResult.swift
- [X] T009 [P] Create FilenameValidator service in BatchFileRename/BatchFileRename/Services/FilenameValidator.swift
- [X] T010 Create RenameViewModel in BatchFileRename/BatchFileRename/ViewModels/RenameViewModel.swift (depends on T005-T008)

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Basic File Renaming with Preview (Priority: P1) 🎯 MVP

**Goal**: Users can add files, configure rename rules, preview changes, and apply renames with basic validation

**Independent Test**: User can add files via drag-and-drop or file selection, set rename rules (prefix, start, step, padding, separator), see preview with original and new names, and apply renames successfully

### Implementation for User Story 1

- [X] T011 [US1] Create BatchFileRenameApp entry point in BatchFileRename/BatchFileRename/App/BatchFileRenameApp.swift
- [X] T012 [US1] Implement file addition logic in RenameViewModel (drag-and-drop and file selection via NSOpenPanel)
- [X] T013 [US1] Create RuleSettingsView in BatchFileRename/BatchFileRename/Views/RuleSettingsView.swift (prefix, start, step, padding, separator, extension toggle inputs)
- [X] T014 [US1] Implement preview generation logic in RenameViewModel (generate new filenames based on RenameRule formula)
- [X] T015 [US1] Create PreviewView in BatchFileRename/BatchFileRename/Views/PreviewView.swift (table showing original name, new name, status)
- [X] T016 [US1] Implement real-time preview updates in RenameViewModel using Combine (debounce text input)
- [X] T017 [US1] Create FileRenamer service in BatchFileRename/BatchFileRename/Services/FileRenamer.swift (basic rename, no 2-pass yet)
- [X] T018 [US1] Create FileListView in BatchFileRename/BatchFileRename/Views/FileListView.swift (display file list with columns: filename, path, extension)
- [X] T019 [US1] Implement basic filename validation in RenameViewModel (use FilenameValidator, mark invalid in preview)
- [X] T020 [US1] Create ContentView in BatchFileRename/BatchFileRename/Views/ContentView.swift (main layout: file list, rule settings, preview)
- [X] T021 [US1] Implement "Apply" button logic in RenameViewModel (execute rename, show success/failure count)
- [X] T022 [US1] Create ResultView in BatchFileRename/BatchFileRename/Views/ResultView.swift (display rename operation results)

**Checkpoint**: At this point, User Story 1 should be fully functional - users can add files, set rules, preview, and rename with basic validation

---

## Phase 4: User Story 2 - File List Management and Sorting (Priority: P2)

**Goal**: Users can sort file list by various criteria and reorder files via drag-and-drop, with preview updating to reflect new order

**Independent Test**: User can sort file list by original name (ascending/descending), creation date, modification date, and drag files to reorder them, with preview numbers updating immediately

### Implementation for User Story 2

- [X] T023 [US2] Implement file list sorting in RenameViewModel (by name, creation date, modification date with ascending/descending)
- [X] T024 [US2] Add sort options UI to FileListView (sort buttons/dropdown)
- [X] T025 [US2] Implement drag-and-drop reordering in FileListView using SwiftUI onMove modifier
- [X] T026 [US2] Update displayOrderIndex in FileItem when files are reordered
- [X] T027 [US2] Trigger preview recalculation when file list order changes (update numbering sequence)

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently - file list can be sorted and reordered with preview updates

---

## Phase 5: User Story 3 - Validation and Safety Features (Priority: P2)

**Goal**: System validates filenames and detects conflicts, performs safe 2-pass renames, and provides detailed error reporting

**Independent Test**: System detects invalid filenames, batch-internal conflicts, filesystem conflicts, performs 2-pass renames safely, and reports detailed success/failure results

### Implementation for User Story 3

- [X] T028 [US3] Create ConflictDetector service in BatchFileRename/BatchFileRename/Services/ConflictDetector.swift
- [X] T029 [US3] Implement batch-internal conflict detection in ConflictDetector (detect duplicate target names within batch)
- [X] T030 [US3] Implement filesystem conflict detection in ConflictDetector (check if target path exists)
- [X] T031 [US3] Integrate ConflictDetector into RenameViewModel preview generation (update PreviewResult status)
- [X] T032 [US3] Update PreviewView to display conflict reasons in status column
- [X] T033 [US3] Implement "Apply" button disable logic when conflicts or invalid filenames exist (FR-012)
- [X] T034 [US3] Update FileRenamer service to implement 2-pass rename approach (temporary names first, then final names)
- [X] T035 [US3] Implement error handling in FileRenamer (collect errors, continue with remaining files)
- [X] T036 [US3] Update RenameOperationResult to include detailed failure reasons (errorReason for each failed item)
- [X] T037 [US3] Update ResultView to display detailed failure information (list of failed items with reasons)
- [X] T038 [US3] Implement background task processing in RenameViewModel for file operations (Task.detached to prevent UI blocking)
- [X] T039 [US3] Implement user-friendly permission alert in RenameViewModel when permission denied errors occur (display alert dialog directing users to System Settings/Security & Privacy) (FR-020) - BatchFileRename/BatchFileRename/ViewModels/RenameViewModel.swift

**Checkpoint**: All user stories should now be independently functional - full validation, conflict detection, safe 2-pass renames, detailed error reporting, and user-friendly permission alerts

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [X] T040 [P] Add error handling for file access permissions (graceful error messages)
- [X] T041 [P] Optimize preview generation performance for large file lists (1000+ files, updates within 1 second)
- [X] T042 [P] Add progress indication for rename operations (progress bar/counter)
- [X] T043 [P] Improve UI responsiveness during bulk operations (ensure background tasks don't block UI)
- [X] T044 [P] Handle edge cases: files without extensions, empty file list, very long filenames
- [X] T045 [P] Add user-friendly error messages throughout the application
- [X] T046 [P] Code cleanup and refactoring (extract common logic, improve code organization)
- [X] T047 [P] Run quickstart.md validation (verify implementation matches quickstart guide)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2)
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - Depends on User Story 1 (uses file list and preview from US1)
- **User Story 3 (P2)**: Can start after Foundational (Phase 2) - Depends on User Story 1 (enhances validation and rename from US1)

### Within Each User Story

- Models before services
- Services before views
- Core implementation before integration
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel (T002, T003)
- All Foundational model tasks marked [P] can run in parallel (T005-T009)
- Once Foundational phase completes, User Story 1 can start
- User Story 2 and User Story 3 can be worked on in parallel after User Story 1 (different areas: sorting vs validation)
- Polish tasks marked [P] can run in parallel (T040, T041, T043, T044, T045)

---

## Parallel Example: User Story 1

```bash
# These tasks can be worked on in parallel after foundational phase:
Task: "Create RuleSettingsView in BatchFileRename/BatchFileRename/Views/RuleSettingsView.swift"
Task: "Create FileListView in BatchFileRename/BatchFileRename/Views/FileListView.swift"
Task: "Create PreviewView in BatchFileRename/BatchFileRename/Views/PreviewView.swift"

# After views are created, these can be done in parallel:
Task: "Implement file addition logic in RenameViewModel"
Task: "Implement preview generation logic in RenameViewModel"
Task: "Create FileRenamer service in BatchFileRename/BatchFileRename/Services/FileRenamer.swift"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently - users can add files, set rules, preview, and rename
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo (file sorting and reordering)
4. Add User Story 3 → Test independently → Deploy/Demo (full validation and safe renames)
5. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (core functionality)
   - (After US1 complete) Developer B: User Story 2 (sorting/reordering)
   - (After US1 complete) Developer C: User Story 3 (validation/safety)
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- User Story 2 and 3 depend on User Story 1 but can be implemented after US1 is complete
- Avoid: vague tasks, same file conflicts, breaking user story independence
