//
//  PreviewView.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import SwiftUI

struct PreviewView: View {
    @ObservedObject var viewModel: RenameViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(String(localized: "ui.title.preview"))
                    .font(.headline)
                Spacer()
                if !viewModel.previewResults.isEmpty {
                    HStack(spacing: 12) {
                        let okCount = viewModel.previewResults.filter { $0.status == .ok }.count
                        let conflictCount = viewModel.previewResults.filter { $0.status == .conflict }.count
                        let invalidCount = viewModel.previewResults.filter { $0.status == .invalid }.count
                        
                        if okCount > 0 {
                            Label("\(okCount)", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.caption)
                        }
                        if conflictCount > 0 {
                            Label("\(conflictCount)", systemImage: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                        }
                        if invalidCount > 0 {
                            Label("\(invalidCount)", systemImage: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            if viewModel.previewResults.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "eye.slash")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary)
                    Text(String(localized: "ui.emptyState.noPreview"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(String(localized: "ui.emptyState.configureRules"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                Spacer()
            } else {
                Table(viewModel.previewResults) {
                    TableColumn(String(localized: "ui.tableColumn.originalName")) { result in
                        Text(result.originalName)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .width(min: 180, ideal: 220)
                    
                    TableColumn(String(localized: "ui.tableColumn.newName")) { result in
                        Text(result.newName)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .width(min: 180, ideal: 220)
                    
                    TableColumn(String(localized: "ui.tableColumn.status")) { result in
                        StatusBadge(status: result.status, reason: result.conflictReason)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .width(min: 180, ideal: 220)
                }
                .tableStyle(.bordered)
            }
            
            VStack(spacing: 12) {
                // Progress bar
                if viewModel.isProcessing {
                    VStack(alignment: .leading, spacing: 4) {
                        ProgressView(value: viewModel.renameProgress) {
                            Text(String(localized: "ui.progress.renaming"))
                                .font(.caption)
                        }
                        Text("\(Int(viewModel.renameProgress * 100))%")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                }
                
                HStack {
                    Spacer()
                    Button(String(localized: "ui.button.applyRename")) {
                        Task {
                            await viewModel.applyRename()
                        }
                    }
                    .disabled(!viewModel.canApply)
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
            }
        }
    }
}

struct StatusBadge: View {
    let status: PreviewStatus
    let reason: String?
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            Text(statusText)
                .font(.caption)
            if let reason = reason {
                Text("• \(reason)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var statusColor: Color {
        switch status {
        case .ok: return .green
        case .conflict: return .orange
        case .invalid: return .red
        }
    }
    
    private var statusText: String {
        switch status {
        case .ok: return String(localized: "ui.status.ok")
        case .conflict: return String(localized: "ui.status.conflict")
        case .invalid: return String(localized: "ui.status.invalid")
        }
    }
}

#Preview {
    let viewModel = RenameViewModel()
    return PreviewView(viewModel: viewModel)
}
