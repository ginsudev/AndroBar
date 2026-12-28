//
//  ThemePickerView.swift
//  AndroBarPrefs
//

import GSCore
import SwiftUI

struct ThemePickerView: View {
    @EnvironmentObject var preferenceStorage: PreferenceStorage
    private let viewModel = ViewModel()

    var body: some View {
        List {
            Section {
                ForEach(viewModel.themes) { theme in
                    Button {
                        preferenceStorage.themeName = theme.id
                    } label: {
                        row(theme: theme)
                    }
                }
            } footer: {
                Text(Copy.customThemes(viewModel.directory))
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(Copy.theme)
    }

    private func row(theme: ThemeModel) -> some View {
        HStack {
            if let twitter = theme.twitter {
                SubtitleText(title: theme.name, subtitle: twitter)
            } else {
                Text(theme.name)
                    .foregroundColor(.primary)
            }
            Spacer()
            CheckmarkView(isSelected: preferenceStorage.themeName == theme.id)
        }
    }
}

struct ThemePickerView_Previews: PreviewProvider {
    static var previews: some View {
        ThemePickerView()
            .environmentObject(PreferenceStorage())
    }
}
