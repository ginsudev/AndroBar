//
//  ButtonOrderingView.swift
//  AndroBarPrefs
//

import GSCore
import SwiftUI

struct ButtonOrderingView: View {
    @EnvironmentObject var preferenceStorage: PreferenceStorage

    var body: some View {
        List {
            Section {
                ForEach(preferenceStorage.buttonPositions, id: \.self) {
                    Text(title(for: $0))
                }
                .onMove { source, destination in
                    preferenceStorage.buttonPositions.move(fromOffsets: source, toOffset: destination)
                }
            } footer: {
                Text(Copy.buttonOrderingDesc)
            }
        }
        .listStyle(.insetGrouped)
        .environment(\.editMode, .constant(.active))
        .navigationTitle(Copy.buttonOrdering)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                AlertRespringButton()
            }
        }
    }

    private func title(for item: String) -> String {
        switch item {
        case "ActionOne": return Copy.leftAction
        case "Back": return Copy.back
        case "Home": return Copy.home
        case "Switcher": return Copy.switcher
        case "ActionTwo": return Copy.rightAction
        default: return item
        }
    }
}

struct ButtonOrderingView_Previews: PreviewProvider {
    static var previews: some View {
        ButtonOrderingView()
            .environmentObject(PreferenceStorage())
    }
}
