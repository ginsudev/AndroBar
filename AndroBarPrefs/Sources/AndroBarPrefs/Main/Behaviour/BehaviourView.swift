//
//  BehaviourView.swift
//  AndroBarPrefs
//

import Comet
import GSCore
import SwiftUI

struct BehaviourView: View {
    @EnvironmentObject var preferenceStorage: PreferenceStorage

    var body: some View {
        Form {
            buttonsSection
            if UIDevice.usesHomeGestures {
                gesturesSection
            }
            feedbackSection
            visibilitySection
            blacklistSection
        }
        .navigationTitle(Copy.behaviour)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                AlertRespringButton()
            }
        }
    }
}

private extension BehaviourView {
    var buttonsSection: some View {
        Section {
            NavigationLink(Copy.actionButtons) {
                ActionButtonsView()
                    .environmentObject(preferenceStorage)
            }
            NavigationLink(Copy.buttonOrdering) {
                ButtonOrderingView()
                    .environmentObject(preferenceStorage)
            }
        } header: {
            Text(Copy.buttons)
        } footer: {
            Text(Copy.buttonsDesc)
        }
    }

    var gesturesSection: some View {
        Section {
            Toggle(isOn: $preferenceStorage.disableGestures) {
                SubtitleText(
                    title: Copy.disableGestures,
                    subtitle: Copy.disableGesturesDesc
                )
            }
        } header: {
            Text(Copy.gestures)
        }
    }

    var feedbackSection: some View {
        Section {
            Picker(Copy.hapticFeedback, selection: $preferenceStorage.hapticFeedback) {
                ForEach(HapticStyle.allCases, id: \.rawValue) {
                    Text($0.title)
                        .tag($0.rawValue)
                }
            }
            Toggle(isOn: $preferenceStorage.useRipple) {
                SubtitleText(
                    title: Copy.ripple,
                    subtitle: Copy.rippleDesc
                )
            }
        } header: {
            Text(Copy.feedback)
        }
    }

    var visibilitySection: some View {
        Section {
            Toggle(isOn: $preferenceStorage.showOnKeyboard) {
                SubtitleText(
                    title: Copy.showOnKeyboard,
                    subtitle: Copy.showOnKeyboardDesc
                )
            }
            Toggle(isOn: $preferenceStorage.showOnLockScreen) {
                SubtitleText(
                    title: Copy.showOnLockScreen,
                    subtitle: Copy.showOnLockScreenDesc
                )
            }
        } header: {
            Text(Copy.visibility)
        }
    }

    var blacklistSection: some View {
        Section {
            AppPicker(
                selectedAppIdentifiers: $preferenceStorage.blacklistedApps,
                title: Copy.blacklist,
                visibleApplicationGroup: .all
            )
        } footer: {
            Text(Copy.blacklistDesc)
        }
    }
}

private extension UIDevice {
    /// Whether swiping up from the bottom edge goes Home. iPhones with a Home button open Control Centre instead.
    static var usesHomeGestures: Bool {
        isFaceIDiPhone || current.userInterfaceIdiom == .pad
    }
}

struct BehaviourView_Previews: PreviewProvider {
    static var previews: some View {
        BehaviourView()
            .environmentObject(PreferenceStorage())
    }
}
