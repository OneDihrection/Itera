//
//  TherapyEvidence.swift
//  Tuntun
//
//  Created by dimaswisodewo on 01/12/2026.
//

import SwiftUI

/// One cited paper: its published title, where it is listed ("PubMed · 2009") and its address.
struct TMEvidenceLink: Identifiable, Hashable {
    let title: String
    let detail: String
    let url: URL

    var id: URL {
        url
    }
}

// MARK: - Source row

/// A compact paper row: a document tile, the title in at most two lines over its listing, and an
/// outward arrow. The whole row opens the paper in Safari; VoiceOver reads the full title.
struct TMEvidenceSourceRow: View {
    let link: TMEvidenceLink

    var body: some View {
        Link(destination: link.url) {
            HStack(spacing: 14) {
                Image(systemName: "doc.text")
                    .typography(size: 16, weight: .semiBold, relativeTo: .callout)
                    .foregroundStyle(TherapyPalette.brandInk)
                    .frame(width: 36, height: 36)
                    .background(
                        TherapyPalette.panel,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: link.title)
                        .typography(size: 17, weight: .semiBold, relativeTo: .callout)
                        .foregroundStyle(TherapyPalette.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(verbatim: link.detail)
                        .typography(size: 15, weight: .regular, relativeTo: .footnote)
                        .foregroundStyle(TherapyPalette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "arrow.up.right")
                    .typography(size: 14, weight: .semiBold, relativeTo: .footnote)
                    .foregroundStyle(TherapyPalette.muted)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(TMTherapySoundButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(link.title), \(link.detail)"))
        .accessibilityHint(Text("evidence.openHint"))
        .accessibilityAddTraits(.isLink)
    }
}

// MARK: - Count link

/// The quiet entry to a topic's sources: "Berdasarkan 4 sumber ilmiah ›". Placed next to the claim it
/// supports. With `expanded` the chevron points down, for a disclosure header.
struct TMEvidenceCountLink: View {
    let count: Int
    var expanded: Bool? = nil
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "book.closed")
                    .accessibilityHidden(true)

                Text("evidence.count \(count)")

                Image(systemName: "chevron.right")
                    .typography(size: 14, weight: .bold, relativeTo: .footnote)
                    .rotationEffect(.degrees(expanded == true ? 90 : 0))
                    .animation(
                        reduceMotion ? nil : .spring(duration: 0.3, bounce: 0),
                        value: expanded
                    )
                    .accessibilityHidden(true)
            }
            .typography(size: 18, weight: .semiBold, relativeTo: .subheadline)
            .foregroundStyle(TherapyPalette.brandInk)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(TMTherapySoundButtonStyle())
        .accessibilityValue(accessibilityState)
    }

    private var accessibilityState: Text {
        switch expanded {
        case .some(true):
            return Text("evidence.expanded")
        case .some(false):
            return Text("evidence.collapsed")
        case nil:
            return Text(verbatim: "")
        }
    }
}

// MARK: - Disclosure

/// Sources folded behind their count, collapsed at first. Opening eases the content in with a
/// short rise; under Reduce Motion it only fades. The toggle can be reversed mid-motion.
struct TMEvidenceDisclosure<Content: View>: View {
    let count: Int
    @ViewBuilder let content: Content

    @State private var expanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TMEvidenceCountLink(count: count, expanded: expanded) {
                withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.3, bounce: 0)) {
                    expanded.toggle()
                }
            }

            if expanded {
                VStack(alignment: .leading, spacing: 4) {
                    content
                }
                .transition(contentTransition)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var contentTransition: AnyTransition {
        guard !reduceMotion else {
            return .opacity
        }

        return .opacity.combined(with: .offset(y: -8))
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Evidence") {
    let links = [
        TMEvidenceLink(
            title: "A self-administered Graded Repetitive Arm Supplementary Program (GRASP): multi-site randomized controlled trial",
            detail: "PubMed · 2009",
            url: URL(string: "https://pubmed.ncbi.nlm.nih.gov/19359633/")!
        ),
        TMEvidenceLink(
            title: "Training finger individuation with a mechatronic–virtual reality system after stroke",
            detail: "PubMed · 2014",
            url: URL(string: "https://pubmed.ncbi.nlm.nih.gov/25542201/")!
        ),
    ]

    VStack(alignment: .leading, spacing: 32) {
        TMEvidenceCountLink(count: 4) {}

        TMEvidenceDisclosure(count: links.count) {
            ForEach(links) { link in
                TMEvidenceSourceRow(link: link)
            }
        }
    }
    .padding(40)
}
#endif
