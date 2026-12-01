//
//  TherapyEvidence.swift
//  Tuntun
//
//  Created by dimaswisodewo on 01/12/2026.
//

import SwiftUI

/// One cited paper: its published title and where it can be read.
struct TMEvidenceLink: Identifiable, Hashable {
    let title: String
    let url: URL

    var id: URL {
        url
    }
}

/// A topic's name, a short plain-language reason and its cited papers. Each paper is a link that
/// opens in Safari; nothing is fetched by the card itself.
struct TMEvidenceTopicCard: View {
    let title: Text
    let summary: Text
    let links: [TMEvidenceLink]
    var fill: Color = TherapyPalette.canvas

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                title
                    .typography(size: 21, weight: .bold, relativeTo: .headline)
                    .foregroundStyle(TherapyPalette.ink)
                    .accessibilityAddTraits(.isHeader)

                summary
                    .typography(size: 18, weight: .regular, relativeTo: .body)
                    .foregroundStyle(TherapyPalette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(links) { link in
                    row(link)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func row(_ link: TMEvidenceLink) -> some View {
        Link(destination: link.url) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: "doc.text")
                    .accessibilityHidden(true)

                Text(verbatim: link.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)

                Image(systemName: "arrow.up.right")
                    .accessibilityHidden(true)
            }
            .typography(size: 17, weight: .medium, relativeTo: .callout)
            .foregroundStyle(TherapyPalette.brandInk)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityHint(Text("evidence.openHint"))
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Evidence topic") {
    TMEvidenceTopicCard(
        title: Text(verbatim: "Sentuh Jempol ke Jari"),
        summary: Text(verbatim: "Melatih jempol menyentuh jari dan koordinasi jari."),
        links: [
            TMEvidenceLink(
                title: "A self-administered Graded Repetitive Arm Supplementary Program (GRASP)",
                url: URL(string: "https://pubmed.ncbi.nlm.nih.gov/19359633/")!
            ),
            TMEvidenceLink(
                title: "Training finger individuation with a mechatronic–virtual reality system after stroke",
                url: URL(string: "https://pubmed.ncbi.nlm.nih.gov/25542201/")!
            ),
        ]
    )
    .padding(40)
}
#endif
