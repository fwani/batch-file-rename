//
//  FileListView.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import SwiftUI
import UniformTypeIdentifiers

struct FileListView: View {
    @ObservedObject var viewModel: RenameViewModel
    
    var body: some View {
        VStack {
            HStack {
                Button(String(localized: "ui.button.addFiles")) {
                    viewModel.addFiles()
                }
                Spacer()
                
                if !viewModel.fileItems.isEmpty {
                    Menu {
                        ForEach(FileSortOption.allCases) { option in
                            Button(action: {
                                viewModel.sortFiles(by: option)
                            }) {
                                HStack {
                                    Text(option.displayName)
                                    if viewModel.sortOption == option {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Label(String(localized: "ui.button.sort"), systemImage: "arrow.up.arrow.down")
                    }
                    
                    Button(String(localized: "ui.button.removeAll")) {
                        viewModel.fileItems.removeAll()
                        viewModel.generatePreview()
                    }
                    .foregroundColor(.red)
                }
            }
            .padding()
            
            if viewModel.fileItems.isEmpty {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(String(localized: "ui.emptyState.noFiles"))
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text(String(localized: "ui.emptyState.dragFiles"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            } else {
                List {
                    ForEach(viewModel.fileItems) { item in
                        FileItemRow(item: item) {
                            viewModel.removeFile(item)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.removeFile(viewModel.fileItems[index])
                        }
                    }
                    .onMove { source, destination in
                        viewModel.moveFiles(from: source, to: destination)
                    }
                }
            }
        }
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            Task {
                var urls: [URL] = []
                for provider in providers {
                    if let item = try? await provider.loadItem(forTypeIdentifier: "public.file-url", options: nil),
                       let data = item as? Data,
                       let urlString = String(data: data, encoding: .utf8),
                       let fileURL = URL(string: urlString) {
                        urls.append(fileURL)
                    }
                }
                if !urls.isEmpty {
                    await MainActor.run {
                        viewModel.addFiles(from: urls)
                    }
                }
            }
            return true
        }
    }
    
}

struct FileItemRow: View {
    let item: FileItem
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.originalFilename)
                    .font(.headline)
                HStack {
                    Text(item.originalPath.deletingLastPathComponent().path)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    if let ext = item.extension {
                        Text(ext)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.secondary.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
                    .font(.system(size: 18))
            }
            .buttonStyle(.plain)
            .help(String(localized: "ui.button.removeFile"))
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    FileListView(viewModel: RenameViewModel())
}
