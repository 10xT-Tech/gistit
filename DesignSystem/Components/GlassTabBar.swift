//
//  GlassTabBar.swift
//  EnglishHelper — DesignSystem
//
//  The app's floating Liquid Glass tab bar: the SYSTEM UITabBar, used standalone. Not inside a
//  TabView / UITabBarController — the main screens live side by side so a swipe can slide one over
//  its live neighbour, and TabView only renders the selected tab. A standalone UITabBar still draws
//  the iOS 26 bar and keeps all of its behaviour: glass capsule, the selection lens you can press
//  and drag across the items, Reduce Transparency, Large Content Viewer, tab-bar accessibility.
//
//  Placement: like a UITabBarController's bar, its frame runs down to the screen edge (UIKit's height
//  includes the bottom safe area) — `ignoresSafeArea` lets it sit where the system puts it.
//  IMPORTANT: On iOS 26/27, `NavigationStack` does NOT inherit an outer `.safeAreaInset(edge: .bottom)`
//  applied outside it (nor does a `.safeAreaInset` view that ignores the bottom safe area add inset).
//  Instead, `.glassTabBar(items:selection:isVisible:)` measures the live `UITabBar`'s above-safe-area
//  height (`bounds.height - safeAreaInsets.bottom`), publishes it via `@Environment(\.glassTabBarHeight)`,
//  and lays the real `UITabBar` in `.overlay(alignment: .bottom)`. Each screen hosted inside a tab's
//  `NavigationStack` (and its pushed destinations) applies `.clearGlassTabBar()` to reserve that exact
//  bottom safe area so neither fixed layouts (Online) nor scrolled results tuck underneath the capsule.
//

import SwiftUI
import UIKit

public struct GlassTabBarItem: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let systemImage: String

    public init(id: String, title: String, systemImage: String) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
    }
}

public extension EnvironmentValues {
    /// Height of the floating `GlassTabBar` above the hardware bottom safe area (`0` when hidden or
    /// outside the main tab shell). Consumed by `.clearGlassTabBar()` inside each tab's `NavigationStack`.
    @Entry var glassTabBarHeight: CGFloat = 0
}

public extension View {
    /// Attaches the standalone Liquid Glass tab bar at the bottom of the screen and publishes its
    /// above-safe-area height into the environment for `.clearGlassTabBar()`.
    func glassTabBar(
        items: [GlassTabBarItem],
        selection: Binding<String>,
        isVisible: Bool = true
    ) -> some View {
        modifier(GlassTabBarModifier(items: items, selection: selection, isVisible: isVisible))
    }

    /// Reserves the floating Liquid Glass tab bar's height in this screen's bottom safe area.
    /// Apply inside every tab's `NavigationStack` root and pushed `navigationDestination`.
    func clearGlassTabBar() -> some View {
        modifier(ClearGlassTabBarModifier())
    }
}

private struct GlassTabBarModifier: ViewModifier {
    let items: [GlassTabBarItem]
    @Binding var selection: String
    let isVisible: Bool
    /// Standard iPhone `UITabBar` height above the bottom safe area (`83 - 34 = 49 pt`); updated
    /// dynamically from the live `UITabBar`'s actual layout so it stays accurate across OS versions.
    @State private var aboveSafeAreaHeight: CGFloat = 49

    func body(content: Content) -> some View {
        content
            .environment(\.glassTabBarHeight, isVisible ? aboveSafeAreaHeight : 0)
            .overlay(alignment: .bottom) {
                if isVisible {
                    GlassTabBar(items: items, selection: $selection) { measured in
                        if abs(aboveSafeAreaHeight - measured) > 0.5 {
                            aboveSafeAreaHeight = measured
                        }
                    }
                }
            }
    }
}

private struct ClearGlassTabBarModifier: ViewModifier {
    @Environment(\.glassTabBarHeight) private var tabBarHeight

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            if tabBarHeight > 0 {
                Color.clear
                    .frame(height: tabBarHeight)
                    .allowsHitTesting(false)
            }
        }
    }
}

public struct GlassTabBar: View {
    private let items: [GlassTabBarItem]
    @Binding private var selection: String
    private let onMeasureAboveSafeArea: ((CGFloat) -> Void)?

    public init(
        items: [GlassTabBarItem],
        selection: Binding<String>,
        onMeasureAboveSafeArea: ((CGFloat) -> Void)? = nil
    ) {
        self.items = items
        self._selection = selection
        self.onMeasureAboveSafeArea = onMeasureAboveSafeArea
    }

    public var body: some View {
        SystemTabBar(
            items: items,
            selection: $selection,
            onMeasureAboveSafeArea: onMeasureAboveSafeArea
        )
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

private struct SystemTabBar: UIViewRepresentable {
    let items: [GlassTabBarItem]
    @Binding var selection: String
    let onMeasureAboveSafeArea: ((CGFloat) -> Void)?

    func makeUIView(context: Context) -> MeasuringTabBar {
        let bar = MeasuringTabBar()
        bar.delegate = context.coordinator
        // Monochrome design: the selected item is told apart by the system's selection pill, not color.
        bar.tintColor = UIColor(Tokens.Content.primary)
        bar.onMeasureAboveSafeArea = onMeasureAboveSafeArea
        return bar
    }

    func updateUIView(_ bar: MeasuringTabBar, context: Context) {
        context.coordinator.items = items
        context.coordinator.select = { selection = $0 }
        bar.onMeasureAboveSafeArea = onMeasureAboveSafeArea
        // Titles follow the in-app language, so they can change while the bar is alive.
        if bar.items?.map(\.title) != items.map(\.title) {
            bar.items = items.enumerated().map { index, item in
                let tabItem = UITabBarItem(title: item.title, image: Self.image(item.systemImage), tag: index)
                tabItem.accessibilityIdentifier = "tab.\(item.id)"
                return tabItem
            }
        }
        if let index = items.firstIndex(where: { $0.id == selection }), bar.selectedItem?.tag != index {
            bar.selectedItem = bar.items?[index]
        }
    }

    /// UIKit's height already includes the bottom safe area; `ignoresSafeArea` lays it over that
    /// area so the floating glass capsule sits where the system puts it.
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: MeasuringTabBar, context: Context) -> CGSize? {
        let width = proposal.width ?? uiView.bounds.width
        return CGSize(width: width,
                      height: uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    /// The system tab bar fills its icons; UIKit doesn't do it for us, so prefer the `.fill` variant.
    private static func image(_ name: String) -> UIImage? {
        UIImage(systemName: name.hasSuffix(".fill") ? name : name + ".fill") ?? UIImage(systemName: name)
    }

    final class Coordinator: NSObject, UITabBarDelegate {
        var items: [GlassTabBarItem] = []
        var select: (String) -> Void = { _ in }

        func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
            guard items.indices.contains(item.tag) else { return }
            select(items[item.tag].id)
        }
    }
}

private final class MeasuringTabBar: UITabBar {
    var onMeasureAboveSafeArea: ((CGFloat) -> Void)?
    private var lastReported: CGFloat = -1

    override func layoutSubviews() {
        super.layoutSubviews()
        reportHeightIfNeeded()
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        reportHeightIfNeeded()
    }

    private func reportHeightIfNeeded() {
        guard bounds.height > 0 else { return }
        let aboveSafeArea = max(0, bounds.height - safeAreaInsets.bottom)
        guard abs(aboveSafeArea - lastReported) > 0.5 else { return }
        lastReported = aboveSafeArea
        let callback = onMeasureAboveSafeArea
        Task { @MainActor in
            callback?(aboveSafeArea)
        }
    }
}
