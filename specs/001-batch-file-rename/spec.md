# Feature Specification: Batch File Rename Tool

**Feature Branch**: `001-batch-file-rename`  
**Created**: 2026-01-11  
**Status**: Draft  
**Input**: User description: "@prd.md 참고해서 스펙 정리"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Basic File Renaming with Preview (Priority: P1)

사용자는 여러 파일을 선택하여 동일한 규칙으로 일괄 리네임하고, 변경 전 결과를 미리 확인한 후 적용할 수 있습니다.

**Why this priority**: 이는 핵심 기능으로, 사용자가 이 도구를 사용하는 주요 목적입니다. 미리보기 없이는 안전하지 않고, 규칙 설정 없이는 기능이 완성되지 않습니다.

**Independent Test**: 사용자가 파일을 추가하고, 리네임 규칙(Prefix, 시작 번호, 증가값, 패딩, 구분자)을 설정한 후, 미리보기에서 변경 결과를 확인하고 적용 버튼을 눌러 파일명이 변경되는 것을 확인할 수 있습니다.

**Acceptance Scenarios**:

1. **Given** 사용자가 앱을 실행했을 때, **When** 파일을 드래그&드롭하거나 "파일 추가" 버튼을 클릭하여 여러 파일을 선택하면, **Then** 파일 리스트에 원본 파일명, 경로, 확장자가 표시됩니다.

2. **Given** 파일 리스트에 파일들이 추가된 상태에서, **When** 사용자가 Prefix, 시작 번호(Start), 증가값(Step), 패딩 자릿수(Width), 구분자(없음/_/-/공백)를 설정하면, **Then** 미리보기 테이블에 변경 전 이름과 변경 후 이름이 실시간으로 표시됩니다.

3. **Given** 미리보기에서 변경 결과를 확인한 상태에서, **When** 충돌이나 유효하지 않은 파일명이 없을 때 "적용" 버튼을 클릭하면, **Then** 파일명이 실제로 변경되고 성공/실패 결과가 표시됩니다.

4. **Given** 리네임 규칙을 설정한 상태에서, **When** 확장자 유지 토글이 ON(기본값)이면, **Then** 변경 후 파일명에 원본 확장자가 유지됩니다.

5. **Given** 미리보기에서 충돌이나 유효하지 않은 파일명이 감지된 상태에서, **When** "적용" 버튼을 클릭하려고 하면, **Then** 버튼이 비활성화되거나 경고 다이얼로그가 표시됩니다.

---

### User Story 2 - File List Management and Sorting (Priority: P2)

사용자는 파일 리스트를 다양한 기준으로 정렬하거나 드래그하여 재정렬할 수 있습니다.

**Why this priority**: 파일 리네임 순서를 제어하는 기능으로, 사용자가 원하는 순서대로 파일명을 부여할 수 있게 합니다. 기본 기능 다음으로 중요합니다.

**Independent Test**: 사용자가 파일 리스트에서 원본 이름, 생성일, 수정일 기준으로 정렬하거나, 드래그하여 사용자 지정 순서로 재정렬할 수 있습니다. 재정렬 후 미리보기에서 번호가 새로운 순서에 따라 업데이트되는 것을 확인할 수 있습니다.

**Acceptance Scenarios**:

1. **Given** 파일 리스트에 여러 파일이 있는 상태에서, **When** 사용자가 원본 이름(오름차순/내림차순), 생성일, 수정일 기준으로 정렬 옵션을 선택하면, **Then** 파일 리스트가 선택한 기준으로 정렬됩니다.

2. **Given** 파일 리스트에 여러 파일이 있는 상태에서, **When** 사용자가 파일을 드래그하여 다른 위치로 이동시키면, **Then** 파일 순서가 변경되고 미리보기에서 새로운 순서에 따라 번호가 재계산됩니다.

3. **Given** 파일 리스트에 파일이 있는 상태에서, **When** 사용자가 파일을 선택하고 삭제(리스트에서 제거)하면, **Then** 해당 파일이 리스트에서 제거되고 미리보기에서도 제외됩니다.

---

### User Story 3 - Validation and Safety Features (Priority: P2)

시스템은 파일명 유효성과 충돌을 검증하고, 안전한 방식으로 파일명을 변경합니다.

**Why this priority**: 파일 손상이나 데이터 손실을 방지하기 위한 핵심 안전 기능입니다. 검증 없이는 사용자가 잘못된 파일명이나 충돌이 있는 상태에서 변경을 수행할 수 없습니다.

**Independent Test**: 시스템이 macOS 파일명에 불가한 문자를 감지하고, 같은 작업 내에서 결과 이름 중복을 감지하며, 실제 디스크에 동일 이름이 존재하는 경우를 감지합니다. 또한 2-pass 방식으로 안전하게 파일명을 변경합니다.

**Acceptance Scenarios**:

1. **Given** 리네임 규칙을 설정한 상태에서, **When** 결과 파일명에 macOS에서 불가한 문자(예: /)가 포함되거나 빈 문자열이 되면, **Then** 미리보기에서 해당 항목이 "Invalid" 상태로 표시됩니다.

2. **Given** 여러 파일을 리네임하려는 상태에서, **When** 같은 작업 내에서 결과 파일명이 중복되면, **Then** 미리보기에서 해당 항목들이 "Conflict" 상태로 표시됩니다.

3. **Given** 파일명을 변경하려는 상태에서, **When** 같은 폴더에 이미 동일한 이름의 파일이 존재하면, **Then** 미리보기에서 해당 항목이 "Conflict" 상태로 표시됩니다.

4. **Given** 검증을 통과한 파일들이 있는 상태에서, **When** "적용" 버튼을 클릭하면, **Then** 시스템은 먼저 모든 파일을 임시 이름으로 변경한 후, 최종 이름으로 변경하는 2-pass 방식을 사용합니다.

5. **Given** 파일명 변경이 부분적으로 실패한 상태에서, **When** 변경 작업이 완료되면, **Then** 성공 개수와 실패 개수가 표시되고, 실패한 항목과 실패 이유가 표시됩니다.

6. **Given** 파일 접근 권한이 거부된 상태에서, **When** 사용자가 파일을 리네임하려고 하면, **Then** 시스템은 사용자에게 폴더 접근 권한을 System Settings/Security & Privacy에서 부여해야 한다는 안내 알림을 표시합니다.

---

### Edge Cases

- 파일이 없을 때 규칙 설정 패널만 보이는 경우는 어떻게 처리하나요?
- 수백~수천 개의 파일을 추가했을 때 UI 응답성이 유지되나요?
- 파일 접근 권한이 없을 때 어떻게 처리하나요?
- 파일명 변경 중 앱이 종료되면 어떻게 처리하나요? (2-pass 방식에서 첫 번째 pass 완료 후 종료된 경우)
- 확장자가 없는 파일은 어떻게 처리하나요?
- 같은 폴더에 동일한 이름의 파일이 여러 개 선택된 경우는 어떻게 처리하나요?
- 파일명 길이 제한(macOS 파일명 최대 길이)을 초과하는 경우는 어떻게 처리하나요?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST allow users to add files to the rename list via drag-and-drop or file selection dialog
- **FR-002**: System MUST display file list with columns: original filename, path (abbreviated), and extension
- **FR-003**: System MUST allow users to remove files from the list without renaming
- **FR-004**: System MUST provide rename rule settings: Prefix (text input), Start number, Step value, Padding width (digit count), Separator (none/_/-/space), and Extension preservation toggle (default ON)
- **FR-005**: System MUST generate new filenames based on the formula: `newBaseName = prefix + separator + zeroPaddedNumber` where `number = start + index * step`
- **FR-006**: System MUST preserve original file extensions by default when generating new filenames
- **FR-007**: System MUST provide a preview table showing: original name, new name, and status (OK/Conflict/Invalid)
- **FR-008**: System MUST update preview table in real-time when rename rules are changed
- **FR-009**: System MUST validate filenames against macOS filename restrictions (invalid characters, empty strings)
- **FR-010**: System MUST detect conflicts within the same batch (duplicate target names)
- **FR-011**: System MUST detect conflicts with existing files in the same directory
- **FR-012**: System MUST disable "Apply" button or show warning dialog when conflicts or invalid filenames exist
- **FR-013**: System MUST perform file renaming using a 2-pass approach: first to temporary names, then to final names
- **FR-014**: System MUST display rename results: success count, failure count, and failure reasons for each failed item
- **FR-015**: System MUST allow users to sort file list by: original name (ascending/descending), creation date, modification date
- **FR-016**: System MUST allow users to reorder files via drag-and-drop, with preview updating to reflect new order
- **FR-017**: System MUST handle bulk file operations (hundreds to thousands of files) without blocking the UI
- **FR-018**: System MUST perform rename operations in background tasks to maintain UI responsiveness
- **FR-019**: System MUST respect platform file access permissions (user-selected files via standard file selection dialog)
- **FR-020**: System MUST display a user-friendly notification/alert when file access permission is denied, explaining that the user needs to grant folder access permissions via System Settings/Security & Privacy

### Key Entities *(include if feature involves data)*

- **File Item**: Represents a file selected for renaming. Attributes: original path, original filename, extension, creation date, modification date, display order index
- **Rename Rule**: Configuration for generating new filenames. Attributes: prefix (text), start number, step value, padding width, separator option, extension preservation flag
- **Preview Result**: Generated rename preview for a file item. Attributes: original name, new name, status (OK/Conflict/Invalid), conflict reason (if applicable)
- **Rename Operation Result**: Outcome of a rename operation. Attributes: success count, failure count, failed items with reasons

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can successfully rename 100 files with custom rules (prefix + numbered sequence) in under 5 minutes from file selection to completion
- **SC-002**: System detects and prevents all filename conflicts and invalid filenames before applying changes (100% validation coverage)
- **SC-003**: System handles 1000 files in the file list without UI freezing (preview updates within 1 second of rule changes)
- **SC-004**: File rename operations complete successfully for 95% or more of valid files when no conflicts exist
- **SC-005**: Users can preview rename results before applying, with real-time updates when changing rules (preview updates within 0.5 seconds)
- **SC-006**: System prevents file corruption or data loss during rename operations (files remain accessible with correct names after operation)
- **SC-007**: Users can reorder files via drag-and-drop and see preview update immediately to reflect the new numbering sequence

## Assumptions

- Users have appropriate file access permissions for selected files
- Files are located on local file system or mounted volumes (not network locations with special restrictions)
- macOS file system supports standard file rename operations
- File paths do not exceed macOS path length limitations during rename operations
- Users understand basic file management concepts (file extensions, paths)

## Out of Scope (MVP)

- Undo/Redo functionality and rename history
- Regular expression pattern matching or template tokens (e.g., {date})
- Folder creation, moving, or copying operations
- Finder extension integration (Service menu)
- Complete rollback on partial failure (partial success with failure list is acceptable for MVP)
