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
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(String(localized: "ui.title.renameRules"))
                    .font(.headline)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    if !viewModel.renameRule.prefix.isEmpty {
                        Text(String(format: String(localized: "ui.label.prefix"), viewModel.renameRule.prefix))
                            .font(.caption)
                    } else {
                        Text(String(localized: "ui.label.noPrefix"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Text(String(format: String(localized: "ui.label.startStep"), viewModel.renameRule.startNumber, viewModel.renameRule.stepValue))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            Divider()
            
            Form {
                Section(String(localized: "ui.section.prefix")) {
                    TextField(String(localized: "ui.placeholder.prefix"), text: $viewModel.renameRule.prefix)
                }
                
                Section(String(localized: "ui.section.numbering")) {
                    HStack {
                        Text(String(localized: "ui.label.startNumber"))
                        Spacer()
                        TextField("", value: $viewModel.renameRule.startNumber, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text(String(localized: "ui.label.stepValue"))
                        Spacer()
                        TextField("", value: $viewModel.renameRule.stepValue, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text(String(localized: "ui.label.paddingWidth"))
                        Spacer()
                        TextField("", value: $viewModel.renameRule.paddingWidth, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                    }
                }
                
                Section(String(localized: "ui.section.separator")) {
                    Picker(String(localized: "ui.section.separator"), selection: $viewModel.renameRule.separator) {
                        ForEach(SeparatorOption.allCases, id: \.self) { option in
                            Text(option.displayName).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    if viewModel.renameRule.separator == .custom {
                        TextField(String(localized: "ui.placeholder.customSeparator"), text: $viewModel.renameRule.customSeparator)
                    }
                    
                    if !viewModel.renameRule.prefix.isEmpty {
                        Text(String(format: String(localized: "ui.label.preview"), "\(viewModel.renameRule.prefix)\(viewModel.renameRule.separatorString)001"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(String(localized: "ui.section.options")) {
                    Toggle(String(localized: "ui.toggle.preserveExtension"), isOn: $viewModel.renameRule.preserveExtension)
                }
            }
            .formStyle(.grouped)
        }
    }
}

#Preview {
    RuleSettingsView(viewModel: RenameViewModel())
}
