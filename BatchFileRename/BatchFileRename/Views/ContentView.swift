//
//  ContentView.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var viewModel = RenameViewModel()
    
    var body: some View {
        HSplitView {
            // Left side: File List
            FileListView(viewModel: viewModel)
                .frame(minWidth: 300, idealWidth: 400)
            
            // Right side: Rules and Preview
            VStack(spacing: 0) {
                // Rule Settings
                RuleSettingsView(viewModel: viewModel)
                    .frame(height: 300)
                
                Divider()
                
                // Preview
                PreviewView(viewModel: viewModel)
            }
            .frame(minWidth: 500, idealWidth: 600)
        }
        .sheet(item: $viewModel.operationResult) { result in
            ResultView(result: result)
        }
        .alert("Permission Denied", isPresented: $viewModel.showingPermissionAlert) {
            Button("Open System Settings") {
                // Open System Settings to Privacy & Security (Full Disk Access or Files and Folders)
                // This URL scheme works on macOS 12+ and 13+
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles") {
                    NSWorkspace.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("File access permission is denied. Please grant folder access permissions in System Settings > Privacy & Security > Full Disk Access or Files and Folders.")
        }
    }
}

#Preview {
    ContentView()
}
