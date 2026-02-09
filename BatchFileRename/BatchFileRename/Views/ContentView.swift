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
                .frame(minWidth: 300, idealWidth: 400, maxWidth: 600)
                .help(String(localized: "ui.help.addFiles"))
            
            // Rule Settings
            RuleSettingsView(viewModel: viewModel)
                .frame(minWidth: 350, idealWidth: 400, maxWidth: 500)
                .help(String(localized: "ui.help.configureRules"))
            
            // Preview
            PreviewView(viewModel: viewModel)
                .frame(minWidth: 600, idealWidth: 650, maxWidth: 800)
                .help(String(localized: "ui.help.preview"))
        }
        .sheet(item: $viewModel.operationResult) { result in
            ResultView(result: result)
        }
        .alert(String(localized: "ui.alert.permissionTitle"), isPresented: $viewModel.showingPermissionAlert) {
            Button(String(localized: "ui.button.openSystemSettings")) {
                // Open System Settings to Privacy & Security
                // Try different URL schemes for different macOS versions
                var settingsURL: URL?
                
                // macOS 13+ (Ventura+)
                if #available(macOS 13.0, *) {
                    settingsURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")
                } else {
                    // macOS 12 and earlier
                    settingsURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")
                }
                
                if let url = settingsURL {
                    NSWorkspace.shared.open(url)
                } else {
                    // Fallback: open System Preferences
                    NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Library/PreferencePanes/Security.prefPane"))
                }
            }
            Button(String(localized: "ui.button.cancel"), role: .cancel) { }
        } message: {
            Text(String(localized: "ui.alert.permissionMessage"))
        }
    }
}

#Preview {
    ContentView()
}
