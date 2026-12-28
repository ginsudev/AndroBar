//
//  ActionButtonsView.swift
//  AndroBarPrefs
//

import Comet
import GSCore
import SwiftUI

struct ActionButtonsView: View {
    @EnvironmentObject var preferenceStorage: PreferenceStorage

    var body: some View {
        Form {
            section(
                title: Copy.leftAction,
                action: $preferenceStorage.actionTypeOne,
                app: $preferenceStorage.appOne
            )
            section(
                title: Copy.rightAction,
                action: $preferenceStorage.actionTypeTwo,
                app: $preferenceStorage.appTwo
            )
        }
        .navigationTitle(Copy.actionButtons)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                AlertRespringButton()
            }
        }
    }

    private func section(title: String, action: Binding<Int>, app: Binding<String>) -> some View {
        Section {
            Picker(Copy.action, selection: action.animation()) {
                ForEach(Action.allCases, id: \.rawValue) {
                    Text($0.title)
                        .tag($0.rawValue)
                }
            }
            if Action(rawValue: action.wrappedValue) == .openApplication {
                AppPicker(
                    selectedAppIdentifier: app,
                    title: Copy.application,
                    visibleApplicationGroup: .all
                )
            }
        } header: {
            Text(title)
        }
    }
}

struct ActionButtonsView_Previews: PreviewProvider {
    static var previews: some View {
        ActionButtonsView()
            .environmentObject(PreferenceStorage())
    }
}
