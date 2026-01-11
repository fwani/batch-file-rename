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
            Text("Preview")
                .font(.headline)
                .padding(.horizontal)
            
            if viewModel.previewResults.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "eye.slash")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary)
                    Text("No preview available")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Add files and configure rename rules")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                Spacer()
            } else {
                Table(viewModel.previewResults) {
                    TableColumn("Original Name") { result in
                        Text(result.originalName)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .width(min: 200, ideal: 250)
                    
                    TableColumn("New Name") { result in
                        Text(result.newName)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .width(min: 200, ideal: 250)
                    
                    TableColumn("Status") { result in
                        StatusBadge(status: result.status, reason: result.conflictReason)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .width(min: 150, ideal: 200)
                }
                .tableStyle(.bordered)
            }
            
            VStack(spacing: 12) {
                // Progress bar
                if viewModel.isProcessing {
                    VStack(alignment: .leading, spacing: 4) {
                        ProgressView(value: viewModel.renameProgress) {
                            Text("Renaming files...")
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
                    Button("Apply Rename") {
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
        case .ok: return "OK"
        case .conflict: return "Conflict"
        case .invalid: return "Invalid"
        }
    }
}

#Preview {
    let viewModel = RenameViewModel()
    return PreviewView(viewModel: viewModel)
}
