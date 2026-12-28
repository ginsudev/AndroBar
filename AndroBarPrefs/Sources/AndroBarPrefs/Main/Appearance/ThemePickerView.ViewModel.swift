//
//  ThemePickerView.ViewModel.swift
//  AndroBarPrefs
//

import Foundation
import GSCore

extension ThemePickerView {
    struct ViewModel {
        let themes: [ThemeModel]
        let directory = "/Library/Application Support/AndroBar/Themes/".rootify

        init() {
            let directoryURL = URL(fileURLWithPath: directory, isDirectory: true)
            let folders = try? FileManager.default.contentsOfDirectory(
                at: directoryURL,
                includingPropertiesForKeys: nil,
                options: .skipsHiddenFiles
            )

            themes = (folders ?? [])
                .filter { FileManager.default.fileExists(atPath: $0.appendingPathComponent("home.png").path) }
                .map { folder in
                    // Themes made for older versions don't have an info.json.
                    let info = (try? Data(contentsOf: folder.appendingPathComponent("info.json")))
                        .flatMap { try? JSONDecoder().decode(ThemeInfo.self, from: $0) }
                    return ThemeModel(
                        id: folder.lastPathComponent,
                        name: info?.name ?? folder.lastPathComponent,
                        twitter: info?.twitter
                    )
                }
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
    }
}
