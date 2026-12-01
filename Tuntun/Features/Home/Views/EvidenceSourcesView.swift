//
//  EvidenceSourcesView.swift
//  Tuntun
//
//  Created by dimaswisodewo on 01/12/2026.
//

import SwiftUI

/// "Sumber Ilmiah": the research behind each exercise, session step and progress figure, with a
/// short reason per topic and links that open in Safari. From Preferences it lists every group;
/// from an exercise's intro it opens on that exercise and the safety topic, with a way to the rest.
/// The content is static, so the page has no view model.
struct TMEvidenceSourcesView: View {
    private let focusExerciseID: String?
    private let router: any HomeRouterProtocol

    /// Set once the caregiver asks for every source from an exercise's sources.
    @State private var showsAll = false

    init(
        focusExerciseID: String?,
        router: any HomeRouterProtocol
    ) {
        self.focusExerciseID = focusExerciseID
        self.router = router
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                disclaimer

                if let focusedTopic, !showsAll {
                    focused(focusedTopic)
                } else {
                    allGroups
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
        }
        .background(TherapyPalette.canvas)
        .foregroundStyle(TherapyPalette.ink)
        .navigationTitle("evidence.title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Opened from an intro, the page is the panel's root and needs its own way out.
            if focusExerciseID != nil {
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.done") {
                        router.dismissPanel()
                    }
                    .typography(.headline)
                    .frame(minHeight: 64)
                }
            }
        }
    }

    private var focusedTopic: EvidenceTopic? {
        guard let focusExerciseID else {
            return nil
        }

        return ExerciseEvidence.topic(forExerciseID: focusExerciseID)
    }

    // MARK: - Sections

    private var disclaimer: some View {
        Label {
            Text("evidence.disclaimer")
                .typography(size: 18, weight: .regular, relativeTo: .body)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "info.circle")
                .foregroundStyle(TherapyPalette.success)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            TherapyPalette.progressCanvas,
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
    }

    private func focused(_ topic: EvidenceTopic) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            card(topic)

            card(ExerciseEvidence.safety)

            TMTherapyTextButton(
                title: "evidence.showAll",
                symbol: "list.bullet"
            ) {
                showsAll = true
            }
        }
    }

    private var allGroups: some View {
        VStack(alignment: .leading, spacing: 32) {
            ForEach(EvidenceGroup.allCases) { group in
                VStack(alignment: .leading, spacing: 16) {
                    Text(LocalizedStringKey(group.titleKey))
                        .typography(.title3, weight: .bold)
                        .accessibilityAddTraits(.isHeader)

                    ForEach(group.topics) { topic in
                        card(topic)
                    }
                }
            }

            Text("evidence.method")
                .typography(.footnote)
                .foregroundStyle(TherapyPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func card(_ topic: EvidenceTopic) -> some View {
        TMEvidenceTopicCard(
            title: Text(LocalizedStringKey(topic.titleKey)),
            summary: Text(LocalizedStringKey(topic.summaryKey)),
            links: topic.sources.map { TMEvidenceLink(title: $0.title, url: $0.url) },
            fill: TherapyPalette.progressCanvas
        )
    }
}
