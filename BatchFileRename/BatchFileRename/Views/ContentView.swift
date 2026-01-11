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
        .alert("파일 접근 권한 필요", isPresented: $viewModel.showingPermissionAlert) {
            Button("시스템 설정 열기") {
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
            Button("취소", role: .cancel) { }
        } message: {
            Text("파일 이름을 변경하려면 파일 접근 권한이 필요합니다.\n\n시스템 설정 > 개인 정보 보호 및 보안 > 전체 디스크 접근 권한에서 이 앱을 추가해주세요.\n\n또는 파일 선택 대화상자를 통해 파일을 선택하면 자동으로 권한이 부여됩니다.")
        }
    }
}

#Preview {
    ContentView()
}
