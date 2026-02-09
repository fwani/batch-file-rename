//
//  ResultView.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import SwiftUI

struct ResultView: View {
    let result: RenameOperationResult
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(String(localized: "ui.title.renameComplete"))
                .font(.title2)
                .bold()
            
            HStack(spacing: 30) {
                StatBox(title: String(localized: "ui.stat.total"), value: "\(result.totalFiles)", color: .blue)
                StatBox(title: String(localized: "ui.stat.success"), value: "\(result.successCount)", color: .green)
                StatBox(title: String(localized: "ui.stat.failed"), value: "\(result.failureCount)", color: .red)
            }
            
            if !result.failedItems.isEmpty {
                Divider()
                
                Text(String(localized: "ui.title.failedItems"))
                    .font(.headline)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(result.failedItems) { failedItem in
                            FailedItemRow(failedItem: failedItem)
                        }
                    }
                }
                .frame(maxHeight: 300)
            }
            
            Spacer()
            
            HStack {
                Spacer()
                Button(String(localized: "ui.button.close")) {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 500, height: 400)
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.title)
                .bold()
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct FailedItemRow: View {
    let failedItem: FailedRenameItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(failedItem.fileItem.originalFilename)
                .font(.headline)
            Text(failedItem.errorReason)
                .font(.caption)
                .foregroundColor(.red)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.1))
        .cornerRadius(6)
    }
}

#Preview {
    var result = RenameOperationResult(totalFiles: 10)
    result.addSuccess()
    result.addSuccess()
    result.addFailure(
        fileItem: FileItem(
            originalPath: URL(fileURLWithPath: "/test/file.txt"),
            originalFilename: "file.txt"
        ),
        error: .permissionDenied(path: "/test/file.txt")
    )
    return ResultView(result: result)
}
