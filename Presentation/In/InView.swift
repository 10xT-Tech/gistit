//
//  InView.swift
//  EnglishHelper — Presentation
//
//  Unified "Get it" screen — brings text, clipboard, voice, photo, and Online live translation
//  together on one page.
//  Layout (Translate / Explain modes):
//   • Top: SegmentedSelector (Explain | Translate | Online)
//   • Text mode: GlassField → always-visible primary Translate/Explain button → hairline divider
//     "or choose a source" → 4 equal stacked glass buttons (Paste / Take a photo / From library / Speak)
//   • Photo mode (auto-runs on capture/pick): photo preview with close (×) → per-block cards or
//     scene explanation; tapping Explain (lightbulb) on any photo block jumps to text Explain here
//     with a one-tap "Back to photo" pill.
//   • Online mode: collapsible Original pane + focused Translation pane + bottom controls bar.
//

import SwiftUI
import UIKit    // UIPasteboard.changedNotification (re-arms Paste on in-app copies)
import PhotosUI
import Domain
import DesignSystem

public struct InView: View {
    @State private var model: InViewModel
    @State private var photo: PhotoTranslateViewModel
    @State private var libraryItem: PhotosPickerItem?
    @FocusState private var fieldFocused: Bool
    /// Dynamic-Type-scaled body line height — sizes the text box and the compact Original pane.
    @ScaledMetric(relativeTo: .body) private var bodyLineHeight = Tokens.Text.body.lineHeight
    /// Bumped on every primary/paste tap for impact haptic feedback.
    @State private var actionTapCount = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AppUIState.self) private var ui
    @Environment(SubscriptionState.self) private var subscription

    public init(model: InViewModel, photo: PhotoTranslateViewModel) {
        self.model = model
        self.photo = photo
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                if model.mode == .online {
                    // Online mode: the page NEVER scrolls as a whole — panes scroll internally.
                    // Wrapped in a non-moving ScrollView so the navigation bar keeps its expanded
                    // inlineLarge title identical to every other main screen.
                    GeometryReader { geometry in
                        ScrollView(.vertical) {
                            onlineSection
                                .padding(Tokens.Space.s20)
                                .frame(width: geometry.size.width, height: geometry.size.height,
                                       alignment: .top)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                } else {
                    VerticalScrollView {
                        VStack(spacing: Tokens.Space.s20) {
                            if model.needsAPIKey { apiKeyBanner }
                            if model.showsPhoto && (photo.imageData != nil || photo.phase == .failed) {
                                photoWorkflowSection
                            } else {
                                textWorkflowSection
                            }
                        }
                        .padding(Tokens.Space.s20)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .clearGlassTabBar()
            .navigationTitle(Loc.t("Понять", "Get it"))
            .settingsTrigger()
            .onDisappear { model.screenDisappeared() }
            .onAppear { model.refreshClipboardState() }
            .task { await model.monitorClipboard() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { model.refreshClipboardState() }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in
                model.refreshClipboardState()
            }
            .sheet(isPresented: $model.showMicPriming) { micPrimingSheet }
            .sheet(isPresented: $photo.showCameraPriming) { cameraPrimingSheet }
            .fullScreenCover(isPresented: $photo.presentCamera) {
                CameraPicker(
                    onImage: { data in
                        Task {
                            let prepared = await ImagePreparation.prepare(data) ?? data
                            syncPhotoModeWithCurrent()
                            model.showPhoto()
                            photo.didCapture(prepared)
                        }
                    },
                    onCancel: { photo.cameraCancelled() }
                )
                .ignoresSafeArea()
            }
            #if DEBUG
            // App Store screenshots: `-screenshotPhoto <path>` loads that file as if picked from the library.
            .task { await loadScreenshotPhoto() }
            #endif
            .onChange(of: libraryItem) { _, item in
                guard let item else { return }
                Task {
                    syncPhotoModeWithCurrent()
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let prepared = await ImagePreparation.prepare(data) {
                        model.showPhoto()
                        photo.didPickFromLibrary(prepared)
                    } else {
                        model.showPhoto()
                        photo.imageLoadFailed()
                    }
                    libraryItem = nil
                }
            }
            .alert(Loc.t("Сохранение", "Saving"), isPresented: saveErrorBinding) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(model.saveError ?? photo.saveError ?? "")
            }
        }
    }

    #if DEBUG
    private static var screenshotPhotoLoaded = false

    private func loadScreenshotPhoto() async {
        let args = ProcessInfo.processInfo.arguments
        guard !Self.screenshotPhotoLoaded, let index = args.firstIndex(of: "-screenshotPhoto"), index + 1 < args.count,
              let data = FileManager.default.contents(atPath: args[index + 1]),
              let prepared = await ImagePreparation.prepare(data) else { return }
        Self.screenshotPhotoLoaded = true
        syncPhotoModeWithCurrent()
        model.showPhoto()
        photo.didPickFromLibrary(prepared)
    }
    #endif

    private var saveErrorBinding: Binding<Bool> {
        Binding(
            get: { model.saveError != nil || photo.saveError != nil },
            set: {
                if !$0 {
                    model.clearSaveError()
                    photo.clearSaveError()
                }
            }
        )
    }

    // MARK: Mode selector (shared across text, photo, and Online)

    private var firstWindowContentHeight: CGFloat { 4 * bodyLineHeight }
    private var firstWindowTotalHeight: CGFloat { firstWindowContentHeight + 2 * Tokens.Space.s16 }
    private var compactOriginalContentHeight: CGFloat { 2.6 * bodyLineHeight }

    private var modeSelector: some View {
        SegmentedSelector(
            InViewModel.Mode.allCases,
            selected: model.mode,
            label: { $0.title },
            badgeIcon: { option in
                option == .online && !subscription.tier.canUseLiveTranslation ? "lock" : nil
            },
            accessibilityID: "getit.mode",
            onSelect: { selectUnifiedMode($0) }
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Loc.t("Режим", "Mode"))
    }

    private func selectUnifiedMode(_ newMode: InViewModel.Mode) {
        model.selectMode(newMode)
        switch newMode {
        case .explain: photo.routeMode(.explain)
        case .translate: photo.routeMode(.translate)
        case .online: break
        }
    }

    private func syncPhotoModeWithCurrent() {
        photo.routeMode(model.mode == .translate ? .translate : .explain)
    }

    // MARK: Text / Idle Workflow

    private var textWorkflowSection: some View {
        VStack(spacing: Tokens.Space.s20) {
            VStack(spacing: Tokens.Space.s12) {
                modeSelector

                if model.canReturnToPhoto && photo.imageData != nil {
                    HStack {
                        Button {
                            fieldFocused = false
                            model.returnToPhoto()
                            syncPhotoModeWithCurrent()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 12, weight: .semibold))
                                Text(Loc.t("Назад к фото", "Back to photo"))
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundStyle(Tokens.Content.primary)
                            .padding(.horizontal, Tokens.Space.s12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Tokens.Fill.default))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("getit.backToPhoto")
                        Spacer(minLength: 0)
                    }
                }

                GlassField(
                    Loc.t("Текст на изучаемом языке", "Text in the language you're learning"),
                    text: $model.source,
                    accessibilityID: "getit.input",
                    fixedHeight: firstWindowTotalHeight
                ) {
                    fieldFocused = false
                    model.submit()
                }
                .focused($fieldFocused)

                // Always visible, disabled until there is text to submit.
                EHButton(
                    actionTitle,
                    icon: actionIcon,
                    kind: .primary,
                    fillWidth: true,
                    accessibilityID: "getit.action"
                ) {
                    fieldFocused = false
                    actionTapCount += 1
                    model.submit()
                }
                .disabled(!actionEnabled)
                .sensoryFeedback(.impact(weight: .medium), trigger: actionTapCount)
            }

            textContentSection
        }
    }

    @ViewBuilder private var textContentSection: some View {
        switch model.phase {
        case .idle, .listening:
            VStack(spacing: Tokens.Space.s12) {
                sourceDivider
                fourInputButtons
                if model.mode == .explain && !subscription.tier.hasUnlimitedExplanations {
                    Text(Loc.t("Бесплатно: 1 объяснение раз в 5 мин", "Free: 1 explanation every 5 min"))
                        .textStyle(Tokens.Text.caption)
                        .foregroundStyle(Tokens.Content.tertiary)
                        .multilineTextAlignment(.center)
                        .padding(.top, Tokens.Space.s4)
                }
            }

        case .processing:
            LoadingView(model.mode == .explain ? Loc.t("Объясняю…", "Explaining…") : Loc.t("Перевожу…", "Translating…"))
                .padding(.top, Tokens.Space.s24)

        case .result:
            textResultSection

        case .failed:
            if model.needsSubscription {
                VStack(spacing: Tokens.Space.s12) {
                    StatusView(
                        systemImage: "lock",
                        title: Loc.t("Лимит бесплатного плана", "Free plan limit"),
                        message: model.errorMessage,
                        actionTitle: Loc.t("Оформить подписку", "Subscribe"),
                        action: { ui.showPaywall = true }
                    )
                    if model.mode == .explain && model.canSubmit {
                        EHButton(
                            Loc.t("Перевести бесплатно", "Translate for free"),
                            icon: "character.book.closed",
                            kind: .glass,
                            fillWidth: true
                        ) {
                            selectUnifiedMode(.translate)
                        }
                    }
                }
            } else {
                StatusView(
                    systemImage: model.isOffline ? "wifi.slash" : "exclamationmark.triangle",
                    title: model.isOffline ? Loc.t("Нет соединения", "No connection") : Loc.t("Не получилось", "Something went wrong"),
                    message: model.errorMessage,
                    actionTitle: model.canSubmit ? Loc.t("Повторить", "Retry") : nil,
                    action: model.canSubmit ? { model.submit() } : nil
                )
            }
        }
    }

    private var sourceDivider: some View {
        HStack(spacing: Tokens.Space.s12) {
            Rectangle()
                .fill(Tokens.Hairline.default)
                .frame(height: Tokens.Hairline.width)
            Text(Loc.t("или выберите источник", "or choose a source"))
                .textStyle(Tokens.Text.caption)
                .foregroundStyle(Tokens.Content.tertiary)
                .fixedSize()
            Rectangle()
                .fill(Tokens.Hairline.default)
                .frame(height: Tokens.Hairline.width)
        }
        .accessibilityHidden(true)
    }

    /// 4 equal-weight stacked input sources: Paste → Take a photo → From library → Speak.
    private var fourInputButtons: some View {
        VStack(spacing: Tokens.Space.s12) {
            // 1. Paste (system UIPasteControl in glass style when clipboard has usable text)
            Group {
                if model.canPaste {
                    PasteAction(accessibilityID: "getit.paste", style: .glass) { text in
                        fieldFocused = false
                        actionTapCount += 1
                        model.pasteIntoInput(text)
                    } onReadAndPaste: {
                        fieldFocused = false
                        actionTapCount += 1
                        let before = model.source
                        Task { await model.pasteFromClipboard(replacing: before) }
                    }
                } else {
                    EHButton(
                        Loc.t("Вставить", "Paste"),
                        icon: "doc.on.clipboard",
                        kind: .glass,
                        fillWidth: true,
                        accessibilityID: "getit.paste"
                    ) {}
                    .disabled(true)
                }
            }

            // 2. Camera (auto-runs on capture)
            EHButton(
                Loc.t("Снять фото", "Take a photo"),
                icon: "camera",
                kind: .glass,
                fillWidth: true,
                accessibilityID: "getit.camera"
            ) {
                fieldFocused = false
                syncPhotoModeWithCurrent()
                photo.cameraTapped()
            }
            .disabled(!CameraPicker.isAvailable || model.isListening || model.phase == .processing)

            // 3. Photo library (auto-runs on pick)
            PhotosPicker(selection: $libraryItem, matching: .images) {
                PhotoLibraryGlassLabel()
            }
            .disabled(model.isListening || model.phase == .processing)
            .opacity(model.isListening || model.phase == .processing ? 0.4 : 1)
            .accessibilityIdentifier("getit.library")
            .accessibilityLabel(Loc.t("Выбрать фото из галереи", "Choose a photo from the library"))

            // 4. Voice push-to-talk (at the bottom for natural one-handed thumb hold)
            MicButton(
                status: micStatus,
                title: micCaption,
                kind: .glass,
                accessibilityID: "getit.mic",
                onPressBegan: {
                    fieldFocused = false
                    model.micPressBegan()
                },
                onPressEnded: { model.micPressEnded() },
                onPressCancelled: { model.micPressCancelled() }
            )
            .accessibilityLabel(Loc.t("Говорить", "Speak"))
            .accessibilityValue(model.isListening ? Loc.t("Слушаю", "Listening") : Loc.t("Готов", "Ready"))
            .accessibilityHint(model.isListening
                ? (model.mode == .translate
                    ? Loc.t("Коснитесь, чтобы остановить и перевести", "Tap to stop and translate")
                    : Loc.t("Коснитесь, чтобы остановить и получить объяснение", "Tap to stop and get an explanation"))
                : Loc.t("Зажмите и говорите на изучаемом языке; сигнал отметит начало записи",
                        "Hold and speak in the language you're learning; a tone marks the start"))
        }
    }

    private var textResultSection: some View {
        VStack(spacing: Tokens.Space.s16) {
            if let explanation = model.explanation {
                ExplanationCardView(
                    studied: model.sourceText,
                    explanation: explanation,
                    isPlaying: model.isPlaying,
                    onPlay: { model.play() },
                    isSaved: model.isSaved,
                    onToggleSave: { model.toggleSave() }
                )
            } else if !model.translations.isEmpty {
                translationCard(model.translations)
            }
            EHButton(
                Loc.t("Новое выражение", "New phrase"),
                icon: "arrow.triangle.2.circlepath",
                kind: .glass,
                fillWidth: true
            ) {
                photo.reset()
                model.reset()
            }
        }
    }

    // MARK: Photo Workflow (unified inside Get it)

    private var photoWorkflowSection: some View {
        VStack(spacing: Tokens.Space.s16) {
            modeSelector

            PhotoWorkflowContent(
                model: photo,
                libraryItem: $libraryItem,
                onClosePhoto: {
                    photo.reset()
                    model.showText(keepPhotoReturn: false)
                },
                onCameraTap: {
                    syncPhotoModeWithCurrent()
                    photo.cameraTapped()
                },
                onExplainPhrase: { phrase in
                    model.explainPhraseFromPhoto(phrase)
                },
                onTranslateForFree: {
                    selectUnifiedMode(.translate)
                },
                onOpenPaywall: {
                    ui.showPaywall = true
                }
            )
        }
    }

    // MARK: Online (live translation — improved reading UX)

    private var onlineSection: some View {
        VStack(spacing: Tokens.Space.s12) {
            modeSelector
            if model.needsLiveAPIKey { sonioxKeyBanner }
            else if liveNeedsSubscription { liveSubscriptionBanner }

            LiveTranscriptView(
                text: model.liveText,
                isStreaming: model.isLiveListening,
                isPaused: model.isLivePaused,
                directionSummary: model.liveDirectionSummary,
                originalLanguageCode: model.liveOriginalLanguageCode,
                directionLabels: model.liveDirectionLabels,
                initialReversed: model.liveInitialReversed,
                elapsedAt: { model.liveElapsed(at: $0) },
                showOriginal: model.showLiveOriginal,
                fontSize: model.liveFontSize,
                onToggleOriginal: { model.toggleLiveOriginal() },
                onCycleFontSize: { model.cycleLiveFontSize() },
                smallPaneContentHeight: compactOriginalContentHeight
            ) {
                VStack(spacing: Tokens.Space.s8) {
                    if let message = model.liveErrorMessage {
                        Text(message)
                            .textStyle(Tokens.Text.footnote)
                            .foregroundStyle(Tokens.Signal.error)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    HStack(spacing: Tokens.Space.s8) {
                        LiveSideButton(
                            icon: model.isLivePaused ? "play.fill" : "pause.fill",
                            label: model.isLivePaused
                                ? Loc.t("Дальше", "Resume", "Reprendre", "Seguir", "Weiter", "Riprendi")
                                : Loc.t("Пауза", "Pause", "Pause", "Pausa", "Pause", "Pausa"),
                            action: { model.toggleLivePause() }
                        )
                        .disabled(!model.isLiveListening || model.isLiveStopping)

                        ListenButton(
                            isListening: model.isLiveListening,
                            isStopping: model.isLiveStopping,
                            level: model.liveLevel,
                            idleTitle: Loc.t("Слушать", "Listen", "Écouter", "Escuchar", "Zuhören", "Ascolta"),
                            action: {
                                if liveNeedsSubscription { ui.showPaywall = true } else { model.toggleLive() }
                            }
                        )
                        .disabled(model.needsLiveAPIKey)

                        directionToggle
                    }
                }
            }
        }
    }

    private var directionToggle: some View {
        DirectionSwitch(
            leftLabel: StudiedLanguage.current.abbreviation,
            rightLabel: TargetLanguage.current.abbreviation,
            isRightActive: model.isLiveReversed,
            accessibilityTitle: Loc.t("Направление перевода", "Translation direction",
                                      "Sens de traduction", "Dirección de traducción",
                                      "Übersetzungsrichtung", "Direzione di traduzione"),
            accessibilityValue: model.isLiveReversed
                ? "\(TargetLanguage.current.abbreviation)→\(StudiedLanguage.current.abbreviation)"
                : "\(StudiedLanguage.current.abbreviation)→\(TargetLanguage.current.abbreviation)",
            action: { model.toggleLiveDirection() }
        )
        .disabled(model.isLiveStopping)
        .sensoryFeedback(.impact(weight: .medium), trigger: model.isLiveReversed)
    }

    private var liveNeedsSubscription: Bool {
        !subscription.tier.canUseLiveTranslation && !model.isLiveListening
    }

    private var liveSubscriptionBanner: some View {
        HStack(spacing: Tokens.Space.s12) {
            Image(systemName: "lock").foregroundStyle(Tokens.Content.secondary)
            Text(Loc.t("Онлайн-перевод доступен по подписке Gist It Pro.",
                       "Online translation is part of Gist It Pro."))
                .textStyle(Tokens.Text.footnote)
                .foregroundStyle(Tokens.Content.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(Loc.t("Оформить подписку", "Subscribe")) { ui.showPaywall = true }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
        }
        .padding(Tokens.Space.s12)
        .glassPanel(cornerRadius: Tokens.Radius.control)
    }

    private var sonioxKeyBanner: some View {
        HStack(spacing: Tokens.Space.s12) {
            Image(systemName: "key.slash").foregroundStyle(Tokens.Signal.warning)
            Text(Loc.t("Нет ключа Soniox API — онлайн-перевод не работает. Добавьте ключ в Secrets.xcconfig.",
                       "No Soniox API key — online translation won't work. Add a key in Secrets.xcconfig."))
                .textStyle(Tokens.Text.footnote)
                .foregroundStyle(Tokens.Content.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Space.s12)
        .glassPanel(cornerRadius: Tokens.Radius.control)
    }

    // MARK: Derived labels & states

    /// Always checks text presence — Paste is its own dedicated button now.
    private var actionEnabled: Bool {
        model.canSubmit && model.phase != .processing && !model.isListening
    }

    private var actionTitle: String {
        model.mode == .explain ? Loc.t("Объяснить", "Explain") : Loc.t("Перевести", "Translate")
    }

    private var actionIcon: String {
        model.mode == .explain ? "lightbulb" : "character.book.closed"
    }

    private var micCaption: String {
        switch model.micStatus {
        case .listening: Loc.t("Слушаю…", "Listening…")
        case .processing: Loc.t("Минуту…", "One moment…")
        case .idle: Loc.t("Говорить", "Speak")
        }
    }

    private var micStatus: MicButton.Status {
        switch model.micStatus {
        case .idle: .idle
        case .listening: .listening
        case .processing: .processing
        }
    }

    // MARK: Translation Card

    private func translationCard(_ variants: [TranslationVariant]) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s12) {
            HStack(spacing: Tokens.Space.s16) {
                CardTagView(Loc.t("Перевод", "Translation", "Traduction", "Traducción", "Übersetzung", "Traduzione"))
                Spacer(minLength: Tokens.Space.s8)
                if !model.sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button { model.play() } label: {
                        Image(systemName: model.isPlaying ? "speaker.wave.2.fill" : "speaker.wave.2")
                            .font(.system(size: Tokens.Icon.cardAction, weight: .medium))
                            .symbolEffect(.variableColor.iterative, isActive: model.isPlaying)
                            .foregroundStyle(model.isPlaying ? Tokens.Content.primary : Tokens.Content.tertiary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Loc.t("Озвучить", "Play"))

                    Button { model.startExplain(text: model.sourceText) } label: {
                        Image(systemName: "lightbulb")
                            .font(.system(size: Tokens.Icon.cardAction, weight: .medium))
                            .foregroundStyle(Tokens.Content.tertiary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Loc.t("Объяснить", "Explain"))

                    CopyButton(model.sourceText, style: .icon,
                               accessibilityLabel: Loc.t("Скопировать выражение", "Copy expression"))
                    ShareButton(model.sourceText, style: .icon,
                                accessibilityLabel: Loc.t("Поделиться выражением", "Share expression"))
                }
                Button { model.toggleSave() } label: {
                    Image(systemName: model.isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: Tokens.Icon.cardActionProminent, weight: .medium))
                        .foregroundStyle(model.isSaved ? Tokens.Content.primary : Tokens.Content.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(model.isSaved
                    ? Loc.t("Убрать из изучаемого", "Remove from study list")
                    : Loc.t("Сохранить в изучаемое", "Save to study list"))
            }

            Text(model.sourceText)
                .textStyle(Tokens.Text.headline)
                .foregroundStyle(Tokens.Content.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle().fill(Tokens.Hairline.default).frame(height: Tokens.Hairline.width)

            VStack(alignment: .leading, spacing: Tokens.Space.s16) {
                ForEach(Array(variants.enumerated()), id: \.offset) { index, variant in
                    VStack(alignment: .leading, spacing: Tokens.Space.s4) {
                        HStack(alignment: .top, spacing: Tokens.Space.s8) {
                            Text(variant.text)
                                .textStyle(Tokens.Text.body)
                                .foregroundStyle(Tokens.Content.primary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: Tokens.Space.s8)
                            CopyButton(variant.text, style: .icon,
                                       accessibilityLabel: Loc.t("Скопировать перевод", "Copy translation"))
                            ShareButton(variant.text, style: .icon,
                                        accessibilityLabel: Loc.t("Поделиться переводом", "Share translation"))
                        }
                        if !variant.context.isEmpty {
                            Text(variant.context)
                                .textStyle(Tokens.Text.footnote)
                                .foregroundStyle(Tokens.Content.tertiary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if index < variants.count - 1 {
                        Rectangle().fill(Tokens.Hairline.default).frame(height: Tokens.Hairline.width)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
    }

    // MARK: Banners & priming sheets

    private var apiKeyBanner: some View {
        HStack(spacing: Tokens.Space.s12) {
            Image(systemName: "key.slash")
                .foregroundStyle(Tokens.Signal.warning)
            Text(Loc.t("Нет ключа Claude API — перевод не загрузится. Добавьте ключ в Secrets.xcconfig.",
                       "No Claude API key — translation won't load. Add a key in Secrets.xcconfig."))
                .textStyle(Tokens.Text.footnote)
                .foregroundStyle(Tokens.Content.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Space.s12)
        .glassPanel(cornerRadius: Tokens.Radius.control)
    }

    private var micPrimingSheet: some View {
        VStack(spacing: Tokens.Space.s16) {
            Image(systemName: "mic.fill")
                .font(.system(size: 44))
                .foregroundStyle(Tokens.Content.primary)
                .padding(.top, Tokens.Space.s32)
            Text(Loc.t("Доступ к микрофону", "Microphone access"))
                .textStyle(Tokens.Text.title2)
                .foregroundStyle(Tokens.Content.primary)
            Text(Loc.t(
                "Чтобы услышать и перевести речь, приложению нужен микрофон. Диктовка не сохраняется; онлайн-сессии записываются и остаются в Истории.",
                "To hear and translate speech, the app needs the microphone. Dictation isn't stored; online sessions are recorded and kept in History."))
                .textStyle(Tokens.Text.body)
                .foregroundStyle(Tokens.Content.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Tokens.Space.s24)
            Spacer()
            EHButton(Loc.t("Продолжить", "Continue"), kind: .primary, fillWidth: true) { model.confirmPriming() }
                .padding(.horizontal, Tokens.Space.s20)
                .padding(.bottom, Tokens.Space.s24)
        }
        .frame(maxWidth: .infinity)
        .background(Tokens.Surface.background)
        .presentationDetents([.medium])
        .interactiveDismissDisabled()
    }

    private var cameraPrimingSheet: some View {
        VStack(spacing: Tokens.Space.s16) {
            Image(systemName: "camera.fill")
                .font(.system(size: 44))
                .foregroundStyle(Tokens.Content.primary)
                .padding(.top, Tokens.Space.s32)
            Text(Loc.t("Доступ к камере", "Camera access"))
                .textStyle(Tokens.Text.title2)
                .foregroundStyle(Tokens.Content.primary)
            Text(Loc.t("Чтобы распознать английский текст на вывеске или в меню, приложению нужна камера. Фото никуда не отправляется без вашего действия.",
                       "To read English text on a sign or menu, the app needs the camera. Nothing is sent anywhere without your action."))
                .textStyle(Tokens.Text.body)
                .foregroundStyle(Tokens.Content.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Tokens.Space.s24)
            Spacer()
            EHButton(Loc.t("Продолжить", "Continue"), kind: .primary, fillWidth: true) { photo.confirmCameraPriming() }
                .padding(.horizontal, Tokens.Space.s20)
                .padding(.bottom, Tokens.Space.s24)
        }
        .frame(maxWidth: .infinity)
        .background(Tokens.Surface.background)
        .presentationDetents([.medium])
        .interactiveDismissDisabled()
    }
}

/// Compact glass glyph button (Pause) flanking the Listen pill in Online mode.
private struct LiveSideButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Tokens.Content.primary)
                .frame(width: 50, height: 50)
                .glassPanel(cornerRadius: Tokens.Radius.pill)
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(label)
    }
}

/// Two-position language switch for Online mode.
private struct DirectionSwitch: View {
    let leftLabel: String
    let rightLabel: String
    let isRightActive: Bool
    let accessibilityTitle: String
    let accessibilityValue: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    @Namespace private var knob

    var body: some View {
        Button(action: action) {
            HStack(spacing: 2) {
                segment(leftLabel, active: !isRightActive)
                segment(rightLabel, active: isRightActive)
            }
            .padding(4)
            .frame(height: 50)
            .glassPanel(cornerRadius: Tokens.Radius.pill)
            .animation(Tokens.Motion.quick, value: isRightActive)
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(accessibilityValue)
    }

    private func segment(_ text: String, active: Bool) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(active ? Tokens.Content.onSignal : Tokens.Content.secondary)
            .frame(width: 60, height: 42)
            .background {
                if active {
                    Capsule()
                        .fill(Tokens.Signal.live)
                        .matchedGeometryEffect(id: "active", in: knob)
                }
            }
    }
}
