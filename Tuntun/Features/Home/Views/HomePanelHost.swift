//
//  HomePanelHost.swift
//  Tuntun
//
//  Created by dimaswisodewo on 01/12/2026.
//

import SwiftUI

/// The Home panel floating on a frosted backdrop: Preferences (with its own stack, which can push
/// the sources index and its topics) or one exercise's sources opened from its intro. Beranda draws it over
/// its stack and the plan's cover over its page; both bind the same `HomeRouter` state.
struct TMHomePanelHost<Builder: HomePanelBuildable>: View {
    @Binding var panel: HomePanel?
    @Binding var preferencesPath: [PreferencesRoute]
    let builder: Builder

    var body: some View {
        if let shown = panel {
            TMDetailPanel(
                closeTitle: "action.close",
                maxWidth: 720,
                scrollsContent: false,
                showsCloseButton: false
            ) {
                panel = nil
            } content: {
                NavigationStack(path: $preferencesPath) {
                    content(shown)
                        .navigationDestination(for: PreferencesRoute.self) { route in
                            destination(route)
                        }
                }
            }
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func content(_ panel: HomePanel) -> some View {
        switch panel {
        case .practicePreferences:
            builder.buildPracticePreferences()
        case .evidence(let itemID):
            builder.buildEvidenceTopic(
                id: itemID,
                isPanelRoot: true
            )
        }
    }

    @ViewBuilder
    private func destination(_ route: PreferencesRoute) -> some View {
        switch route {
        case .evidenceSources:
            builder.buildEvidenceIndex()
        case .evidenceTopic(let id):
            builder.buildEvidenceTopic(
                id: id,
                isPanelRoot: false
            )
        }
    }
}
