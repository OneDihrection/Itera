//
//  EvidenceTopicView.swift
//  Tuntun
//
//  Created by dimaswisodewo on 02/12/2026.
//

import SwiftUI

/// One topic's sources: its name, one plain sentence, the papers as compact rows that open in
/// Safari, and a one-line safety reminder. Opened from an intro it is the panel's root, with Done
/// and a way to every source; from the index it is pushed and goes back.
struct TMEvidenceTopicView: View {
    private let topic: EvidenceTopic?
    private let isPanelRoot: Bool
    private let router: any HomeRouterProtocol

    init(
        topicID: String,
        isPanelRoot: Bool,
        router: any HomeRouterProtocol
    ) {
        self.topic = ExerciseEvidence.topic(id: topicID)
        self.isPanelRoot = isPanelRoot
        self.router = router
    }

    var body: some View {
        Form {
            if let topic {
                summarySection(topic)
                sourcesSection(topic)
            }

            if isPanelRoot {
                allSourcesSection
            }
        }
        .scrollContentBackground(.hidden)
        .background(TherapyPalette.canvas)
        .listSectionSpacing(24)
        .typography(.body)
        .tint(TherapyPalette.brandInk)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isPanelRoot {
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

    private var title: Text {
        guard let topic else {
            return Text("evidence.title")
        }

        return Text(LocalizedStringKey(topic.titleKey))
    }

    // MARK: - Sections

    private func summarySection(_ topic: EvidenceTopic) -> some View {
        Section {
            Text(LocalizedStringKey(topic.summaryKey))
                .typography(size: 20, weight: .regular, relativeTo: .body)
                .foregroundStyle(TherapyPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
        }
        .listRowBackground(TherapyPalette.progressCanvas)
    }

    private func sourcesSection(_ topic: EvidenceTopic) -> some View {
        Section {
            ForEach(topic.sources) { source in
                TMEvidenceSourceRow(
                    link: TMEvidenceLink(
                        title: source.title,
                        detail: source.detail,
                        url: source.url
                    )
                )
            }
        } header: {
            TMSettingsSectionHeader(title: "evidence.studies", symbol: "book.closed")
        } footer: {
            Text("evidence.safetyLine")
                .typography(.footnote)
                .foregroundStyle(TherapyPalette.muted)
        }
        .listRowBackground(TherapyPalette.progressCanvas)
    }

    /// From an intro, the one way on to the other topics.
    private var allSourcesSection: some View {
        Section {
            Button {
                router.openEvidenceSources()
            } label: {
                HStack {
                    Text("evidence.showAll")
                        .foregroundStyle(TherapyPalette.ink)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .typography(.footnote, weight: .semiBold)
                        .foregroundStyle(TherapyPalette.muted)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .frame(minHeight: 64)
        }
        .listRowBackground(TherapyPalette.progressCanvas)
    }
}
