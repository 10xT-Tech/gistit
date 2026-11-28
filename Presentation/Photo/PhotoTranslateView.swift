//
//  PhotoTranslateView.swift
//  EnglishHelper — Presentation
//
//  Photo translation & explanation content views hosted inside the unified "Get it" screen (`InView`).
//  Keeps the photo preview (with close/reset), timed progress overlay, per-block translation cards
//  (play, explain phrase inline, copy, share, bookmark), and scene explanation card cleanly isolated.
//

import SwiftUI
import UIKit
import PhotosUI
import Domain
import DesignSystem

/// Glass-styled label for the library `PhotosPicker` matching `EHButton(kind: .glass)` pixel-for-pixel.
struct PhotoLibraryGlassLabel: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        HStack(spacing: Tokens.Space.s8) {
            Image(systemName: "photo.on.rectangle")
            Text(Loc.t("Из галереи", "From library"))
        }
        .font(Tokens.Text.headline.font)
        .tracking(-0.2)
        .foregroundStyle(Tokens.Content.primary)
        .frame(minHeight: 50)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Tokens.Space.s20)
        .background {
            if reduceTransparency {
                Capsule().fill(Tokens.Surface.primary)
            } else {
                Capsule().fill(Tokens.Material.glass)
            }
        }
        .clipShape(Capsule())
        .overlay {
            Capsule().strokeBorder(Tokens.Glass.border, lineWidth: Tokens.Hairline.width)
        }
    }
}

/// Active photo workflow body rendered inside `InView` once a photo is captured, picked, or shared.
struct PhotoWorkflowContent: View {
    let model: PhotoTranslateViewModel
    @Binding var libraryItem: PhotosPickerItem?
    let onClosePhoto: () -> Void
    let onCameraTap: () -> Void
    let onExplainPhrase: (String) -> Void
    let onTranslateForFree: () -> Void
    let onOpenPaywall: () -> Void

    var body: some View {
        switch model.phase {
        case .idle:
            EmptyView()
        case .processing:
            processingSection
        case .result:
            resultSection
        case .failed:
            failedSection
        }
    }

    private var uiImage: UIImage? {
        model.imageData.flatMap(UIImage.init(data:))
    }

    private var progressCaption: String {
        model.mode == .explain
            ? Loc.t("Рассматриваю фото…", "Looking at the photo…",
                    "J'observe la photo…", "Observando la foto…",
                    "Betrachte das Foto…", "Osservo la foto…")
            : Loc.t("Распознаю и перевожу…", "Reading and translating…",
                    "Lecture et traduction…", "Leyendo y traduciendo…",
                    "Lese und übersetze…", "Lettura e traduzione…")
    }

    private func photoPreview(_ image: UIImage, maxHeight: CGFloat? = nil) -> some View {
        Image(uiImage: image)
            .resizable()
            .aspectRatio(image.size.width / image.size.height, contentMode: .fit)
            .frame(maxHeight: maxHeight)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card, style: .continuous))
            .overlay(alignment: .topTrailing) {
                Button(action: onClosePhoto) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Tokens.Content.onSignal)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Tokens.Scrim.solid))
                }
                .buttonStyle(.plain)
                .padding(Tokens.Space.s12)
                .accessibilityIdentifier("getit.closePhoto")
                .accessibilityLabel(Loc.t("Убрать фото", "Remove photo"))
            }
    }

    private var processingSection: some View {
        VStack(spacing: Tokens.Space.s16) {
            if let image = uiImage {
                photoPreview(image)
                    .overlay {
                        ZStack {
                            Tokens.Scrim.solid
                            TimedProgressView(progressCaption, expectedDuration: 30)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card, style: .continuous))
                    }
            } else {
                TimedProgressView(progressCaption, expectedDuration: 30)
            }
        }
    }

    private var failedSection: some View {
        VStack(spacing: Tokens.Space.s16) {
            if let image = uiImage {
                photoPreview(image, maxHeight: 220)
            }
            if model.needsSubscription {
                VStack(spacing: Tokens.Space.s12) {
                    StatusView(
                        systemImage: "lock",
                        title: Loc.t("Лимит бесплатного плана", "Free plan limit"),
                        message: model.errorMessage,
                        actionTitle: Loc.t("Оформить подписку", "Subscribe"),
                        action: onOpenPaywall
                    )
                    if model.mode == .explain {
                        EHButton(
                            Loc.t("Перевести бесплатно", "Translate for free"),
                            icon: "character.book.closed",
                            kind: .glass,
                            fillWidth: true,
                            action: onTranslateForFree
                        )
                    }
                }
            } else {
                StatusView(
                    systemImage: model.isOffline ? "wifi.slash" : "exclamationmark.triangle",
                    title: model.isOffline ? Loc.t("Нет соединения", "No connection") : Loc.t("Не получилось", "Something went wrong"),
                    message: model.errorMessage,
                    actionTitle: model.canRetry ? Loc.t("Повторить", "Retry") : nil,
                    action: model.canRetry ? { model.retry() } : nil
                )
            }
            photoFollowUpButtons
        }
    }

    private var resultSection: some View {
        VStack(spacing: Tokens.Space.s16) {
            if let image = uiImage {
                photoPreview(image)
            }
            if model.mode == .translate {
                ForEach(model.blocks) { block in
                    blockCard(block)
                }
            } else if let explanation = model.explanation {
                explanationCard(explanation)
            }
            photoFollowUpButtons
        }
    }

    private var photoFollowUpButtons: some View {
        VStack(spacing: Tokens.Space.s12) {
            if CameraPicker.isAvailable {
                EHButton(Loc.t("Снять фото", "Take a photo"), icon: "camera", kind: .glass, fillWidth: true, action: onCameraTap)
            }
            PhotosPicker(selection: $libraryItem, matching: .images) {
                PhotoLibraryGlassLabel()
            }
            .accessibilityLabel(Loc.t("Выбрать фото из галереи", "Choose a photo from the library"))

            EHButton(
                Loc.t("Новое выражение", "New phrase"),
                icon: "arrow.triangle.2.circlepath",
                kind: .glass,
                fillWidth: true,
                action: onClosePhoto
            )
        }
    }

    private func explanationCard(_ explanation: SceneExplanation) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s12) {
            HStack(spacing: Tokens.Space.s16) {
                CardTagView(Loc.t("Объяснение", "Explanation", "Explication", "Explicación", "Erklärung", "Spiegazione"))
                Spacer(minLength: Tokens.Space.s8)
                CopyButton(explanation.title + "\n\n" + explanation.details, style: .icon,
                           accessibilityLabel: Loc.t("Скопировать объяснение", "Copy explanation"))
                ShareButton(explanation.title + "\n\n" + explanation.details, style: .icon,
                            accessibilityLabel: Loc.t("Поделиться объяснением", "Share explanation"))
            }

            Text(explanation.title)
                .textStyle(Tokens.Text.headline)
                .foregroundStyle(Tokens.Content.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle().fill(Tokens.Hairline.default).frame(height: Tokens.Hairline.width)

            Text(explanation.details)
                .textStyle(Tokens.Text.body)
                .foregroundStyle(Tokens.Content.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
    }

    private func blockCard(_ block: TranslatedBlock) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s12) {
            HStack(spacing: Tokens.Space.s16) {
                CardTagView(Loc.t("Перевод", "Translation", "Traduction", "Traducción", "Übersetzung", "Traduzione"))
                Spacer(minLength: Tokens.Space.s8)
                Button { model.play(block) } label: {
                    Image(systemName: model.isPlaying(block) ? "speaker.wave.2.fill" : "speaker.wave.2")
                        .font(.system(size: Tokens.Icon.cardAction, weight: .medium))
                        .symbolEffect(.variableColor.iterative, isActive: model.isPlaying(block))
                        .foregroundStyle(model.isPlaying(block) ? Tokens.Content.primary : Tokens.Content.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Loc.t("Озвучить", "Play"))

                // Explain ONLY this card's phrase in its own right — keeps the photo cached for one-tap return.
                Button { onExplainPhrase(block.en) } label: {
                    Image(systemName: "lightbulb")
                        .font(.system(size: Tokens.Icon.cardAction, weight: .medium))
                        .foregroundStyle(Tokens.Content.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Loc.t("Объяснить", "Explain"))

                CopyButton(block.en, style: .icon,
                           accessibilityLabel: Loc.t("Скопировать выражение", "Copy expression"))
                ShareButton(block.en, style: .icon,
                            accessibilityLabel: Loc.t("Поделиться выражением", "Share expression"))

                Button { model.toggleSave(block) } label: {
                    Image(systemName: model.isSaved(block) ? "bookmark.fill" : "bookmark")
                        .font(.system(size: Tokens.Icon.cardActionProminent, weight: .medium))
                        .foregroundStyle(model.isSaved(block) ? Tokens.Content.primary : Tokens.Content.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(model.isSaved(block)
                    ? Loc.t("Убрать из изучаемого", "Remove from study list")
                    : Loc.t("Сохранить в изучаемое", "Save to study list"))
            }

            Text(block.en)
                .textStyle(Tokens.Text.headline)
                .foregroundStyle(Tokens.Content.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle().fill(Tokens.Hairline.default).frame(height: Tokens.Hairline.width)

            HStack(alignment: .top, spacing: Tokens.Space.s8) {
                Text(block.ru)
                    .textStyle(Tokens.Text.body)
                    .foregroundStyle(Tokens.Content.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Tokens.Space.s8)
                CopyButton(block.ru, style: .icon,
                           accessibilityLabel: Loc.t("Скопировать перевод", "Copy translation"))
                ShareButton(block.ru, style: .icon,
                            accessibilityLabel: Loc.t("Поделиться переводом", "Share translation"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
    }
}
