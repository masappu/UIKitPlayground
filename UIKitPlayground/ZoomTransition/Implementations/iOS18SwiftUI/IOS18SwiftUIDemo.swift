import SwiftUI
import UIKit

@available(iOS 18.0, *)
enum IOS18SwiftUIDemoLauncher {
    static func makeEntryViewController(cards: [ZoomDemoCard]) -> UIViewController {
        let hostingController = UIHostingController(rootView: IOS18SwiftUIRootView(cards: cards))
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }
}

@available(iOS 18.0, *)
private struct IOS18SwiftUIRootView: View {
    let cards: [ZoomDemoCard]

    @Environment(\.dismiss) private var dismiss
    @Namespace private var transitionNamespace
    @State private var navigationPath: [UUID] = []
    @State private var currentCardID: UUID?
    @State private var listScrollTargetID: UUID?

    var body: some View {
        NavigationStack(path: $navigationPath) {
            IOS18SwiftUIListScreen(
                cards: cards,
                namespace: transitionNamespace,
                listScrollTargetID: $listScrollTargetID,
                onSelect: { cardID in
                    currentCardID = cardID
                    navigationPath = [cardID]
                }
            )
            .navigationTitle("iOS18+ SwiftUI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .navigationDestination(for: UUID.self) { cardID in
                IOS18SwiftUIDetailScreen(
                    cards: cards,
                    startingCardID: cardID,
                    currentCardID: $currentCardID,
                    onRequestDismiss: {
                        listScrollTargetID = currentCardID ?? cardID
                        navigationPath = []
                    }
                )
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationTransition(.zoom(sourceID: currentCardID ?? cardID, in: transitionNamespace))
            }
        }
    }
}

@available(iOS 18.0, *)
private struct IOS18SwiftUIListScreen: View {
    let cards: [ZoomDemoCard]
    let namespace: Namespace.ID
    @Binding var listScrollTargetID: UUID?
    let onSelect: (UUID) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: ZoomDemoLayout.gridSpacing),
        GridItem(.flexible(), spacing: ZoomDemoLayout.gridSpacing),
    ]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVGrid(columns: columns, spacing: ZoomDemoLayout.gridSpacing) {
                    ForEach(cards) { card in
                        Button {
                            onSelect(card.id)
                        } label: {
                            IOS18SwiftUICardView(card: card, emphasis: .compact)
                                .frame(height: ZoomDemoLayout.compactCardHeight)
                                .matchedTransitionSource(id: card.id, in: namespace)
                        }
                        .buttonStyle(.plain)
                        .id(card.id)
                    }
                }
                .padding(.horizontal, ZoomDemoLayout.gridInsets.left)
                .padding(.top, ZoomDemoLayout.gridInsets.top)
                .padding(.bottom, ZoomDemoLayout.gridInsets.bottom)
            }
            .background(Color(uiColor: .systemBackground))
            .onChange(of: listScrollTargetID) { _, newValue in
                guard let newValue else { return }
                withAnimation(.easeInOut(duration: 0.18)) {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
    }
}

@available(iOS 18.0, *)
private struct IOS18SwiftUIDetailScreen: View {
    let cards: [ZoomDemoCard]
    let startingCardID: UUID
    @Binding var currentCardID: UUID?
    let onRequestDismiss: () -> Void

    @State private var scrollPosition: UUID?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black.opacity(0.92)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onRequestDismiss()
                    }

                VStack(spacing: 18) {
                    Spacer(minLength: 0)

                    ScrollView(.horizontal) {
                        LazyHStack(spacing: ZoomDemoLayout.pageSpacing) {
                            ForEach(cards) { card in
                                IOS18SwiftUICardView(card: card, emphasis: .expanded)
                                    .containerRelativeFrame(
                                        .horizontal,
                                        count: 7,
                                        span: 6,
                                        spacing: ZoomDemoLayout.pageSpacing
                                    )
                                    .frame(height: min(max(proxy.size.height * 0.68, 320), 520))
                                    .id(card.id)
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.vertical, 24)
                    }
                    .safeAreaPadding(.horizontal, ZoomDemoLayout.pageSideInset)
                    .scrollIndicators(.hidden)
                    .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
                    .scrollPosition(id: $scrollPosition)

                    IOS18SwiftUIIndicator(
                        cards: cards,
                        currentCardID: currentCardID,
                        onSelect: { cardID in
                            currentCardID = cardID
                            scrollPosition = cardID
                        }
                    )
                    .padding(.bottom, ZoomDemoLayout.pageControlBottomInset)
                }
            }
            .onAppear {
                currentCardID = startingCardID
                scrollPosition = startingCardID
            }
            .onChange(of: scrollPosition) { _, newValue in
                if let newValue {
                    currentCardID = newValue
                }
            }
            .onChange(of: currentCardID) { _, newValue in
                guard scrollPosition == nil else { return }
                scrollPosition = newValue
            }
        }
    }
}

@available(iOS 18.0, *)
private struct IOS18SwiftUIIndicator: View {
    let cards: [ZoomDemoCard]
    let currentCardID: UUID?
    let onSelect: (UUID) -> Void

    var body: some View {
        HStack(spacing: 10) {
            ForEach(cards) { card in
                Button {
                    onSelect(card.id)
                } label: {
                    Circle()
                        .fill(card.id == currentCardID ? Color.white : Color.white.opacity(0.28))
                        .frame(width: card.id == currentCardID ? 10 : 8, height: card.id == currentCardID ? 10 : 8)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

@available(iOS 18.0, *)
private struct IOS18SwiftUICardView: View {
    let card: ZoomDemoCard
    let emphasis: ZoomDemoCardEmphasis

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            card.palette.topColor.swiftUIColor,
                            card.palette.bottomColor.swiftUIColor,
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.14),
                                    .clear,
                                    .black.opacity(0.16),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

            VStack(alignment: .leading, spacing: emphasis == .compact ? 10 : 12) {
                Rectangle()
                    .fill(card.palette.accentColor.swiftUIColor)
                    .frame(width: 42, height: 4)
                    .clipShape(Capsule())

                Text(emphasis == .compact ? "CARD" : "FEATURED CARD")
                    .font(.system(size: emphasis == .compact ? 11 : 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.72))

                Text(card.title)
                    .font(.system(size: emphasis == .compact ? 24 : 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)

                Text(card.subtitle)
                    .font(.system(size: emphasis == .compact ? 14 : 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack {
                HStack {
                    Spacer()
                    Image(systemName: card.symbolName)
                        .font(.system(size: emphasis == .compact ? 26 : 30, weight: .semibold))
                        .foregroundStyle(card.palette.accentColor.swiftUIColor)
                        .frame(width: 64, height: 64)
                        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                Spacer()
            }
            .padding(22)
        }
    }
}
