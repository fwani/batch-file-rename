//
//  RuleSettingsView.swift
//  BatchFileRename
//
//  Created on 2026-01-11.
//

import SwiftUI

struct RuleSettingsView: View {
    @ObservedObject var viewModel: RenameViewModel
    
    var body: some View {
        Form {
            Section("Prefix") {
                TextField("Prefix (optional)", text: $viewModel.renameRule.prefix)
            }
            
            Section("Numbering") {
                HStack {
                    Text("Start Number:")
                    Spacer()
                    TextField("", value: $viewModel.renameRule.startNumber, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                }
                
                HStack {
                    Text("Step Value:")
                    Spacer()
                    TextField("", value: $viewModel.renameRule.stepValue, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                }
                
                HStack {
                    Text("Padding Width:")
                    Spacer()
                    TextField("", value: $viewModel.renameRule.paddingWidth, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                }
            }
            
            Section("Separator") {
                Picker("Separator", selection: $viewModel.renameRule.separator) {
                    ForEach(SeparatorOption.allCases, id: \.self) { option in
                        Text(option.displayName).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                
                if !viewModel.renameRule.prefix.isEmpty {
                    Text("Preview: \(viewModel.renameRule.prefix)\(viewModel.renameRule.separator.separatorString)001")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Options") {
                Toggle("Preserve Extension", isOn: $viewModel.renameRule.preserveExtension)
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    RuleSettingsView(viewModel: RenameViewModel())
}
