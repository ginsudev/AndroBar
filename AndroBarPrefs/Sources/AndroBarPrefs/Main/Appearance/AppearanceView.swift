//
//  AppearanceView.swift
//  AndroBarPrefs
//

import Comet
import GSCore
import SwiftUI

struct AppearanceView: View {
    @EnvironmentObject var preferenceStorage: PreferenceStorage

    var body: some View {
        Form {
            themeSection
            sizeSection
            coloursSection
            iconsSection
        }
        .navigationTitle(Copy.appearance)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                AlertRespringButton()
            }
        }
    }
}

private extension AppearanceView {
    var themeSection: some View {
        Section {
            NavigationLink {
                ThemePickerView()
                    .environmentObject(preferenceStorage)
            } label: {
                HStack {
                    Text(Copy.theme)
                    Spacer()
                    Text(preferenceStorage.themeName)
                        .foregroundColor(.secondary)
                }
            }
        } header: {
            Text(Copy.theming)
        } footer: {
            Text(Copy.themingDesc)
        }
    }

    var sizeSection: some View {
        Section {
            DetailedSlider(
                value: $preferenceStorage.barHeight,
                range: 30...100,
                title: Copy.barHeight
            )
        } header: {
            Text(Copy.size)
        }
    }

    var coloursSection: some View {
        Section {
            Picker(Copy.colouring, selection: $preferenceStorage.colouringStyle.animation()) {
                ForEach(ColouringStyle.allCases, id: \.rawValue) {
                    Text($0.title)
                        .tag($0.rawValue)
                }
            }

            if ColouringStyle(rawValue: preferenceStorage.colouringStyle) == .custom {
                HexColorPicker(selectedColorHex: $preferenceStorage.barColour.cometHex, title: Copy.bar)
                HexColorPicker(selectedColorHex: $preferenceStorage.backColour.cometHex, title: Copy.back)
                HexColorPicker(selectedColorHex: $preferenceStorage.homeColour.cometHex, title: Copy.home)
                HexColorPicker(selectedColorHex: $preferenceStorage.switcherColour.cometHex, title: Copy.switcher)
                HexColorPicker(selectedColorHex: $preferenceStorage.actionOneColour.cometHex, title: Copy.leftAction)
                HexColorPicker(selectedColorHex: $preferenceStorage.actionTwoColour.cometHex, title: Copy.rightAction)
            }
        } header: {
            Text(Copy.colouring)
        } footer: {
            Text(Copy.colouringDesc)
        }
    }

    var iconsSection: some View {
        Section {
            Toggle(isOn: $preferenceStorage.useOriginalImage) {
                SubtitleText(
                    title: Copy.noTinting,
                    subtitle: Copy.noTintingDesc
                )
            }
            Toggle(isOn: $preferenceStorage.dotIcons) {
                SubtitleText(
                    title: Copy.dotIcons,
                    subtitle: Copy.dotIconsDesc
                )
            }
        } header: {
            Text(Copy.icons)
        }
    }
}

struct AppearanceView_Previews: PreviewProvider {
    static var previews: some View {
        AppearanceView()
            .environmentObject(PreferenceStorage())
    }
}
