//
//  LiveTranscriptView.swift
//  EnglishHelper — Presentation
//
//  The Online-mode transcript: a collapsible compact Original pane above a greedy Translation pane,
//  with playback/listening controls at the bottom for easy thumb reach.
//  Features for effortless live reading:
//   • Visual focus on the current utterance (past paragraphs secondary; active paragraph primary
//     and slightly larger; provisional tail tertiary) + subtle top fade when scrolled.
//   • Three font-size presets (`Aa` in the header, persisted).
//   • Collapsible Original pane (persisted) — hides to give Translation almost the full screen.
//   • Live status header: pulsing dot, direction ("EN → RU"), and elapsed session timer.
//   • Floating "Jump to live" pill whenever auto-follow is paused by scrolling up.
//   • Annotated direction dividers ("── RU → EN ──") when direction flips mid-session.
//
//  Performance invariant: committed text is cut into immutable paragraph blocks (`TranscriptBlocks`)
//  so an 8-hour session lays out only the small open tail on each update.
//

import SwiftUI
import UIKit
import Domain
import DesignSystem

/// Shared scroll state of the two panes. `driverPane` is the pane the user is physically dragging —
/// the ONLY writer of `fraction` (the other pane follows), which prevents feedback loops.
struct LiveTranscriptSync: Equatable {
    var fraction: CGFloat = 1
    var driverPane: Int?
    var stickToBottom = true
    /// Bumped when the user taps "Jump to live" so BOTH panes scroll to the bottom immediately.
    var jumpToBottomToken = 0
}

/// Pure formatting helpers for the live transcript (unit-tested).
enum TranscriptFormatting {
    static let rawBoundary = "\n\n⸻\n\n"

    /// Replace raw direction dividers (`\n\n⸻\n\n`) with alternating labeled dividers
    /// (`\n\n── RU → EN ──\n\n`, `\n\n── EN → RU ──\n\n`) starting from the session's initial direction.
    static func annotateDirectionBoundaries(
        _ text: String,
        initialReversed: Bool,
        forward: String,
        reverse: String
    ) -> String {
        guard text.contains(rawBoundary) else { return text }
        let parts = text.components(separatedBy: rawBoundary)
        guard parts.count > 1 else { return text }
        var out = parts[0]
        var reversed = initialReversed
        for segment in parts.dropFirst() {
            reversed.toggle()
            let label = reversed ? reverse : forward
            out += "\n\n── \(label) ──\n\n"
            out += segment
        }
        return out
    }

    /// Split a small trailing text block at the last paragraph break (`\n\n`) into earlier
    /// (past) paragraphs and the active (current) utterance.
    static func splitActiveUtterance(_ text: String) -> (earlier: String, active: String) {
        guard let range = text.range(of: "\n\n", options: .backwards) else {
            return ("", text)
        }
        let earlier = String(text[..<range.upperBound])
        let active = String(text[range.upperBound...])
        return (earlier, active)
    }

    /// Format elapsed seconds as `MM:SS` (or `H:MM:SS` for sessions ≥ 1 hour).
    static func formatElapsed(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}

struct LiveTranscriptView<Controls: View>: View {
    let text: LiveTranslationText
    let isStreaming: Bool
    let isPaused: Bool
    let directionSummary: String
    let originalLanguageCode: String
    let directionLabels: (forward: String, reverse: String)
    let initialReversed: Bool
    let elapsedAt: (Date) -> TimeInterval
    let showOriginal: Bool
    let fontSize: InViewModel.LiveFontSize
    let onToggleOriginal: () -> Void
    let onCycleFontSize: () -> Void
    /// Content height of the compact Original pane when expanded.
    let smallPaneContentHeight: CGFloat
    /// Rendered at the BOTTOM (above the tab bar) for effortless one-handed thumb reach.
    @ViewBuilder let controls: () -> Controls

    @State private var sync = LiveTranscriptSync()

    private var annotatedOriginalFinal: String {
        TranscriptFormatting.annotateDirectionBoundaries(
            text.originalFinal,
            initialReversed: initialReversed,
            forward: directionLabels.forward,
            reverse: directionLabels.reverse
        )
    }

    private var annotatedTranslationFinal: String {
        TranscriptFormatting.annotateDirectionBoundaries(
            text.translationFinal,
            initialReversed: initialReversed,
            forward: directionLabels.forward,
            reverse: directionLabels.reverse
        )
    }

    var body: some View {
        VStack(spacing: Tokens.Space.s12) {
            if showOriginal {
                TranscriptPane(
                    paneID: 0,
                    title: "\(Loc.t("Оригинал", "Original")) · \(originalLanguageCode)",
                    copyText: text.originalFinal + text.originalPending,
                    copyLabel: Loc.t("Скопировать распознанный текст", "Copy the recognized text"),
                    shareLabel: Loc.t("Поделиться распознанным текстом", "Share the recognized text"),
                    finalText: annotatedOriginalFinal,
                    pendingText: text.originalPending,
                    placeholder: isStreaming
                        ? Loc.t("Слушаю…", "Listening…")
                        : Loc.t("Здесь появится распознанная речь", "Recognized speech will appear here",
                                "La parole reconnue apparaîtra ici", "El habla reconocida aparecerá aquí",
                                "Erkannte Sprache erscheint hier", "Il parlato riconosciuto apparirà qui"),
                    fixedHeight: smallPaneContentHeight,
                    emphasizeCurrent: false,
                    fontSize: .regular,
                    showsTopFade: false,
                    showsJumpButton: false,
                    sync: $sync,
                    headerLeading: {
                        Text("\(Loc.t("Оригинал", "Original").uppercased()) · \(originalLanguageCode)")
                            .textStyle(Tokens.Text.caption2)
                            .foregroundStyle(Tokens.Content.tertiary)
                    },
                    headerExtraTrailing: {
                        Button(action: onToggleOriginal) {
                            Text(Loc.t("Скрыть", "Hide"))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Tokens.Content.primary)
                                .padding(.horizontal, Tokens.Space.s8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Tokens.Fill.default))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("online.hideOriginal")
                        .accessibilityLabel(Loc.t("Скрыть оригинал", "Hide original"))
                    }
                )
            }

            TranscriptPane(
                paneID: 1,
                title: Loc.t("Перевод", "Translation", "Traduction", "Traducción", "Übersetzung", "Traduzione"),
                copyText: text.translationFinal + text.translationPending,
                copyLabel: Loc.t("Скопировать перевод", "Copy translation"),
                shareLabel: Loc.t("Поделиться переводом", "Share translation"),
                finalText: annotatedTranslationFinal,
                pendingText: text.translationPending,
                placeholder: isStreaming
                    ? Loc.t("Перевожу…", "Translating…")
                    : Loc.t("Здесь побежит перевод в реальном времени", "The live translation will run here",
                            "La traduction en direct défilera ici", "La traducción en vivo correrá aquí",
                            "Die Live-Übersetzung läuft hier", "La traduzione dal vivo scorrerà qui"),
                fixedHeight: nil,
                emphasizeCurrent: true,
                fontSize: fontSize,
                showsTopFade: true,
                showsJumpButton: true,
                sync: $sync,
                headerLeading: {
                    HStack(spacing: Tokens.Space.s8) {
                        if isStreaming && !isPaused {
                            Circle()
                                .fill(Tokens.Signal.live)
                                .frame(width: 7, height: 7)
                        }
                        Text(directionSummary)
                            .textStyle(Tokens.Text.caption2)
                            .foregroundStyle(Tokens.Content.tertiary)
                        sessionTimerView
                    }
                },
                headerExtraTrailing: {
                    HStack(spacing: Tokens.Space.s8) {
                        if !showOriginal {
                            Button(action: onToggleOriginal) {
                                HStack(spacing: 4) {
                                    Image(systemName: "eye")
                                        .font(.system(size: 11, weight: .semibold))
                                    Text(Loc.t("Оригинал", "Original"))
                                        .font(.system(size: 11, weight: .semibold))
                                }
                                .foregroundStyle(Tokens.Content.primary)
                                .padding(.horizontal, Tokens.Space.s8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Tokens.Fill.default))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("online.showOriginal")
                            .accessibilityLabel(Loc.t("Показать оригинал", "Show original"))
                        }
                        Button(action: onCycleFontSize) {
                            Text("Aa")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(fontSize == .regular ? Tokens.Content.secondary : Tokens.Content.onInvert)
                                .padding(.horizontal, Tokens.Space.s8)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule().fill(fontSize == .regular ? Tokens.Fill.default : Tokens.Surface.invert)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("online.fontSize")
                        .accessibilityLabel(Loc.t("Размер текста", "Text size"))
                        .accessibilityValue(fontSize.rawValue)
                    }
                }
            )

            controls()
        }
        // A NEW session starts with fresh text — re-engage auto-follow even if the user had
        // scrolled away (and paused it) during the previous session.
        .onChange(of: isStreaming) { _, streaming in
            if streaming { sync = LiveTranscriptSync() }
        }
    }

    @ViewBuilder private var sessionTimerView: some View {
        let hasElapsed = isStreaming || elapsedAt(.now) > 0
        if hasElapsed {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let elapsed = elapsedAt(context.date)
                Text(TranscriptFormatting.formatElapsed(elapsed))
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Tokens.Content.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Tokens.Fill.default))
            }
        }
    }
}

/// One scrollable transcript pane. Committed text renders in immutable paragraph blocks; when
/// `emphasizeCurrent` is true, earlier paragraphs recede to `Content.secondary` while the active
/// utterance stands out in `Content.primary` at the chosen font scale.
private struct TranscriptPane<HeaderLeading: View, HeaderExtraTrailing: View>: View {
    let paneID: Int
    let title: String
    let copyText: String
    let copyLabel: String
    let shareLabel: String
    let finalText: String
    let pendingText: String
    let placeholder: String
    let fixedHeight: CGFloat?
    let emphasizeCurrent: Bool
    let fontSize: InViewModel.LiveFontSize
    let showsTopFade: Bool
    let showsJumpButton: Bool
    @Binding var sync: LiveTranscriptSync
    @ViewBuilder let headerLeading: () -> HeaderLeading
    @ViewBuilder let headerExtraTrailing: () -> HeaderExtraTrailing

    @State private var position = ScrollPosition()
    @State private var span: CGFloat = 0

    private struct PaneGeometry: Equatable {
        var offset: CGFloat
        var span: CGFloat
    }

    private var hasContent: Bool {
        !finalText.isEmpty || !pendingText.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s8) {
            HStack(spacing: Tokens.Space.s8) {
                headerLeading()
                Spacer(minLength: Tokens.Space.s4)
                headerExtraTrailing()
                if !copyText.isEmpty {
                    HStack(spacing: Tokens.Space.s12) {
                        CopyButton(copyText, style: .icon, accessibilityLabel: copyLabel)
                        ShareButton(copyText, style: .icon, accessibilityLabel: shareLabel)
                    }
                }
            }

            // A plain vertical ScrollView, NOT `VerticalScrollView`: that one pins its content to the
            // nearest container's width (`containerRelativeFrame`). Here the pane's own width bounds it.
            ScrollView(.vertical) {
                transcriptText
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, showsTopFade && span > 16 ? Tokens.Space.s8 : 0)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .mask {
                if showsTopFade && span > 16 {
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                            .frame(height: 22)
                        Color.black
                    }
                } else {
                    Color.black
                }
            }
            .overlay(alignment: .bottom) {
                if showsJumpButton && !sync.stickToBottom && hasContent {
                    Button {
                        sync.stickToBottom = true
                        sync.driverPane = nil
                        sync.jumpToBottomToken += 1
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 12, weight: .bold))
                            Text(Loc.t("К текущему", "Jump to live"))
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundStyle(Tokens.Content.onInvert)
                        .padding(.horizontal, Tokens.Space.s12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Tokens.Surface.invert))
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, Tokens.Space.s4)
                    .accessibilityIdentifier("online.jumpToLive")
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .animation(Tokens.Motion.quick, value: sync.stickToBottom)
            .scrollPosition($position)
            .onScrollGeometryChange(for: PaneGeometry.self) { geometry in
                PaneGeometry(offset: geometry.contentOffset.y + geometry.contentInsets.top,
                             span: max(0, geometry.contentSize.height - geometry.containerSize.height))
            } action: { _, new in
                span = new.span
                guard sync.driverPane == paneID else { return }
                let fraction = new.span > 0 ? min(1, max(0, new.offset / new.span)) : 1
                sync.fraction = fraction
                sync.stickToBottom = new.span <= 0 || fraction >= 0.98
            }
            .onScrollPhaseChange { _, newPhase in
                if newPhase == .interacting {
                    sync.driverPane = paneID
                } else if newPhase == .idle, sync.driverPane == paneID {
                    sync.driverPane = nil
                }
            }
            .onChange(of: sync.fraction) { _, fraction in
                guard let driver = sync.driverPane, driver != paneID else { return }
                position.scrollTo(y: fraction * span)
            }
            .onChange(of: sync.jumpToBottomToken) { _, _ in
                withAnimation(Tokens.Motion.quick) {
                    position.scrollTo(edge: .bottom)
                }
            }
            .onChange(of: ShownText(final: finalText, pending: pendingText)) { _, _ in
                guard sync.stickToBottom, sync.driverPane == nil else { return }
                position.scrollTo(edge: .bottom)
            }
            .frame(height: fixedHeight)
            .frame(maxHeight: fixedHeight == nil ? .infinity : nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(title): \(finalText) \(pendingText)")
    }

    private struct ShownText: Equatable {
        let final: String
        let pending: String
    }

    @ViewBuilder private var transcriptText: some View {
        if !hasContent {
            Text(placeholder)
                .textStyle(Tokens.Text.body)
                .foregroundStyle(Tokens.Content.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            TranscriptText(
                finalText: finalText,
                pendingText: pendingText,
                emphasizeCurrent: emphasizeCurrent,
                fontSize: fontSize
            )
        }
    }
}

/// The committed text of a pane cut into BLOCKS of whole paragraphs, so that each block is a
/// `Text` of its own. Paragraphs are separated by an empty line ("\n\n" — an utterance ended, or
/// the divider of a direction switch); a block is closed at the first such break after it has
/// `blockSize` of text — a rule of the text BEFORE the break only, so a block, once closed, never
/// changes however the text grows. Every closed block KEEPS the first of the two line breaks: a
/// `Text` ending in a line break draws the empty line itself, so the stack measures what the one
/// `Text` did (to a fraction of a point a block — each `Text` rounds its own height).
/// `closed.joined(separator: "\n") + "\n" + open` is the text again.
///
/// Cut INCREMENTALLY (`take`): the text only grows, so each update reads what came after the last
/// closed block — not the whole transcript again, which is the cost this type exists to remove.
struct TranscriptBlocks: Equatable {
    static let blockSize = 2_000

    private(set) var closed: [String] = []
    private(set) var open = ""
    private var closedLength = 0

    init() {}

    init(_ text: String, blockSize: Int = TranscriptBlocks.blockSize) {
        take(text, blockSize: blockSize)
    }

    mutating func take(_ text: String, blockSize: Int = TranscriptBlocks.blockSize) {
        if !isCutFromTheStart(of: text) {
            closed = []
            closedLength = 0
        }
        let utf8 = text.utf8
        var start = utf8.index(utf8.startIndex, offsetBy: closedLength)
        var index = start
        var size = 0
        while index != utf8.endIndex {
            let next = utf8.index(after: index)
            size += 1
            if size >= blockSize, utf8[index] == 0x0A, next != utf8.endIndex, utf8[next] == 0x0A {
                closed.append(String(text[start..<next]))
                closedLength += size + 1
                start = utf8.index(after: next)
                index = start
                size = 0
            } else {
                index = next
            }
        }
        open = String(text[start...])
    }

    private func isCutFromTheStart(of text: String) -> Bool {
        guard let last = closed.last else { return true }
        let utf8 = text.utf8
        guard utf8.count >= closedLength else { return false }
        let end = utf8.index(utf8.startIndex, offsetBy: closedLength)
        let from = utf8.index(end, offsetBy: -(last.utf8.count + 1))
        return utf8[from..<end].elementsEqual((last + "\n").utf8)
    }
}

/// A pane's transcript: committed text cut into immutable paragraph blocks, with optional visual
/// focus on the active utterance and scalable subtitle font presets.
struct TranscriptText: View {
    let finalText: String
    let pendingText: String
    var blockSize = TranscriptBlocks.blockSize
    var emphasizeCurrent = false
    var fontSize: InViewModel.LiveFontSize = .regular

    @State private var cut = Cut()

    private final class Cut {
        var blocks = TranscriptBlocks()
    }

    private var pastFont: Font {
        let base: CGFloat = switch fontSize {
        case .regular: Tokens.Text.body.size
        case .large: 18.5
        case .subtitles: 20
        }
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: base, weight: .regular)))
    }

    private var activeFont: Font {
        let base: CGFloat = switch fontSize {
        case .regular: 18
        case .large: 21
        case .subtitles: 24
        }
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: base, weight: .medium)))
    }

    private var pendingFont: Font {
        let base: CGFloat = switch fontSize {
        case .regular: 18
        case .large: 21
        case .subtitles: 24
        }
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: base, weight: .regular)))
    }

    var body: some View {
        let blocks = blocks(of: finalText)
        let open = blocks.open.isEmpty && pendingText.isEmpty && !blocks.closed.isEmpty ? " " : blocks.open
        let pastColor = emphasizeCurrent ? Tokens.Content.secondary : Tokens.Content.primary
        VStack(alignment: .leading, spacing: Tokens.Text.body.lineSpacing) {
            ForEach(blocks.closed.indices, id: \.self) { index in
                ClosedBlock(text: blocks.closed[index], emphasizedMode: emphasizeCurrent, fontSize: fontSize)
                    .equatable()
            }
            if emphasizeCurrent {
                let split = TranscriptFormatting.splitActiveUtterance(open)
                Text("\(Text(split.earlier).font(pastFont).foregroundStyle(pastColor))\(Text(split.active).font(activeFont).foregroundStyle(Tokens.Content.primary))\(Text(pendingText).font(pendingFont).foregroundStyle(Tokens.Content.tertiary))")
                    .lineSpacing(Tokens.Text.body.lineSpacing)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("\(Text(open).foregroundStyle(Tokens.Content.primary))\(Text(pendingText).foregroundStyle(Tokens.Content.tertiary))")
                    .textStyle(Tokens.Text.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func blocks(of text: String) -> TranscriptBlocks {
        cut.blocks.take(text, blockSize: blockSize)
        return cut.blocks
    }

    /// Equatable: a closed block never changes, so SwiftUI skips rebuilding/laying it out as the tail grows.
    private struct ClosedBlock: View, Equatable {
        let text: String
        let emphasizedMode: Bool
        let fontSize: InViewModel.LiveFontSize

        var body: some View {
            if emphasizedMode {
                let base: CGFloat = switch fontSize {
                case .regular: Tokens.Text.body.size
                case .large: 18.5
                case .subtitles: 20
                }
                Text(text)
                    .font(Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: base, weight: .regular))))
                    .lineSpacing(Tokens.Text.body.lineSpacing)
                    .foregroundStyle(Tokens.Content.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(text)
                    .textStyle(Tokens.Text.body)
                    .foregroundStyle(Tokens.Content.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
