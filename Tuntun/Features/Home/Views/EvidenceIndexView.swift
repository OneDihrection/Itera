//
//  EvidenceIndexView.swift
//  Tuntun
//
//  Created by dimaswisodewo on 01/12/2026.
//

import SwiftUI

/// "Sumber Ilmiah": every topic with scientific sources, one row each, grouped as in the App Review
/// evidence response. A row opens its topic; the disclaimer is one line, with the full text and
/// the research method folded under "Tentang sumber ini". The content is static, so the page has
/// no view model.
struct TMEvidenceIndexView: View {
    private let router: any HomeRouterProtocol

    init(router: any HomeRouterProtocol) {
        self.router = router
    }

    var body: some View {
        Form {
            aboutSection

            ForEach(EvidenceGroup.allCases) { group in
                section(group)
            }
        }
        .scrollContentBackground(.hidden)
        .background(TherapyPalette.canvas)
        .listSectionSpacing(24)
        .typography(.body)
        .tint(TherapyPalette.brandInk)
        .navigationTitle("evidence.title")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private var aboutSection: some View {
        Section {
            Text("evidence.disclaimer.short")
                .foregroundStyle(TherapyPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)

            DisclosureGroup("evidence.about") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("evidence.disclaimer")

                    Text("evidence.method")
                }
                .typography(.footnote)
                .foregroundStyle(TherapyPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
            }
            .frame(minHeight: 64)
        }
        .listRowBackground(TherapyPalette.progressCanvas)
    }

    private func section(_ group: EvidenceGroup) -> some View {
        Section {
            ForEach(group.topics) { topic in
                row(topic)
            }
        } header: {
            Text(LocalizedStringKey(group.titleKey))
                .typography(.title3, weight: .bold)
                .foregroundStyle(TherapyPalette.ink)
                .textCase(nil)
                .accessibilityAddTraits(.isHeader)
        }
        .listRowBackground(TherapyPalette.progressCanvas)
    }

    /// The topic's name, its number of papers and a chevron; the whole row opens the topic.
    private func row(_ topic: EvidenceTopic) -> some View {
        Button {
            router.openEvidenceTopic(topic.id)
        } label: {
            HStack(spacing: 12) {
                Text(LocalizedStringKey(topic.titleKey))
                    .foregroundStyle(TherapyPalette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(topic.sources.count, format: .number)
                    .foregroundStyle(TherapyPalette.muted)
                    .monospacedDigit()

                Image(systemName: "chevron.right")
                    .typography(.footnote, weight: .semiBold)
                    .foregroundStyle(TherapyPalette.muted)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .frame(minHeight: 64)
        .accessibilityValue(Text("evidence.count \(topic.sources.count)"))
    }
}
