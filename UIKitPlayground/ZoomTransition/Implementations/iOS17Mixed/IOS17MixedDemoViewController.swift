import Combine
import SwiftUI
import UIKit

@available(iOS 17.0, *)
enum IOS17MixedDemoLauncher {
    static func makeEntryViewController(cards: [ZoomDemoCard]) -> UIViewController {
        let listViewController = IOS17MixedListViewController(cards: cards)
        let navigationController = UINavigationController(rootViewController: listViewController)
        navigationController.modalPresentationStyle = .fullScreen
        return navigationController
    }
}

@available(iOS 17.0, *)
private final class IOS17MixedStore: ObservableObject {
    let cards: [ZoomDemoCard]
    @Published var currentCardID: UUID?
    @Published var listScrollTargetID: UUID?

    init(cards: [ZoomDemoCard]) {
        self.cards = cards
    }
}

@available(iOS 17.0, *)
private final class IOS17MixedTransitionRegistry {
    private final class WeakViewBox {
        weak var view: UIView?

        init(view: UIView) {
            self.view = view
        }
    }

    private var storage: [UUID: WeakViewBox] = [:]

    func register(_ view: UIView, for cardID: UUID) {
        storage[cardID] = WeakViewBox(view: view)
    }

    func view(for cardID: UUID) -> UIView? {
        storage[cardID]?.view
    }
}

@available(iOS 17.0, *)
private final class IOS17MixedListViewController: UIViewController {
    private let cards: [ZoomDemoCard]
    private let store: IOS17MixedStore
    private let listRegistry = IOS17MixedTransitionRegistry()
    private lazy var hostingController = UIHostingController(
        rootView: IOS17MixedListScreen(
            cards: cards,
            store: store,
            registry: listRegistry,
            onSelect: { [weak self] cardID in
                self?.presentDetail(for: cardID)
            }
        )
    )

    init(cards: [ZoomDemoCard]) {
        self.cards = cards
        self.store = IOS17MixedStore(cards: cards)
        super.init(nibName: nil, bundle: nil)
        title = "iOS17+ Mixed"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTapped)
        )

        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.backgroundColor = .clear
        view.addSubview(hostingController.view)
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        hostingController.didMove(toParent: self)
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    private func presentDetail(for cardID: UUID) {
        store.currentCardID = cardID
        let detailViewController = IOS17MixedDetailContainerViewController(
            cards: cards,
            store: store,
            initialCardID: cardID
        )
        let transitionController = ZoomDemoModalTransitionController(
            sourceProvider: self,
            destinationProvider: detailViewController,
            currentCardIDProvider: { [weak detailViewController] in
                detailViewController?.currentCardID ?? cardID
            }
        )

        detailViewController.modalPresentationStyle = .custom
        detailViewController.transitioningDelegate = transitionController
        detailViewController.transitionController = transitionController

        present(detailViewController, animated: true)
    }
}

@available(iOS 17.0, *)
extension IOS17MixedListViewController: ZoomDemoTransitionSourceProviding {
    func prepareTransitionSource(for cardID: UUID) {
        store.listScrollTargetID = cardID
        view.layoutIfNeeded()
    }

    func transitionSourceView(for cardID: UUID) -> UIView? {
        listRegistry.view(for: cardID)
    }
}

@available(iOS 17.0, *)
private final class IOS17MixedDetailContainerViewController: UIViewController {
    private let cards: [ZoomDemoCard]
    private let store: IOS17MixedStore
    private let detailRegistry = IOS17MixedTransitionRegistry()
    private let initialCardID: UUID

    var transitionController: ZoomDemoModalTransitionController?
    var currentCardID: UUID {
        store.currentCardID ?? initialCardID
    }

    private lazy var hostingController = UIHostingController(
        rootView: IOS17MixedDetailScreen(
            cards: cards,
            store: store,
            registry: detailRegistry,
            onRequestDismiss: { [weak self] in
                self?.dismissToList()
            }
        )
    )

    init(cards: [ZoomDemoCard], store: IOS17MixedStore, initialCardID: UUID) {
        self.cards = cards
        self.store = store
        self.initialCardID = initialCardID
        super.init(nibName: nil, bundle: nil)
        modalPresentationCapturesStatusBarAppearance = true
        store.currentCardID = initialCardID
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.backgroundColor = .clear
        view.addSubview(hostingController.view)
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        hostingController.didMove(toParent: self)
    }

    private func dismissToList() {
        store.listScrollTargetID = currentCardID
        DispatchQueue.main.async { [weak self] in
            self?.dismiss(animated: true)
        }
    }
}

@available(iOS 17.0, *)
extension IOS17MixedDetailContainerViewController: ZoomDemoTransitionSourceProviding {
    func prepareTransitionSource(for cardID: UUID) {
        store.currentCardID = cardID
        view.layoutIfNeeded()
    }

    func transitionSourceView(for cardID: UUID) -> UIView? {
        detailRegistry.view(for: cardID)
    }
}

@available(iOS 17.0, *)
private struct IOS17MixedListScreen: View {
    let cards: [ZoomDemoCard]
    @ObservedObject var store: IOS17MixedStore
    let registry: IOS17MixedTransitionRegistry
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
                            IOS17MixedCardView(card: card, emphasis: .compact)
                                .frame(height: ZoomDemoLayout.compactCardHeight)
                                .overlay {
                                    IOS17MixedTransitionAnchor(cardID: card.id, registry: registry)
                                        .allowsHitTesting(false)
                                }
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
            .onChange(of: store.listScrollTargetID) { _, newValue in
                guard let newValue else { return }
                withAnimation(.easeInOut(duration: 0.18)) {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
    }
}

@available(iOS 17.0, *)
private struct IOS17MixedDetailScreen: View {
    let cards: [ZoomDemoCard]
    @ObservedObject var store: IOS17MixedStore
    let registry: IOS17MixedTransitionRegistry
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
                                IOS17MixedCardView(card: card, emphasis: .expanded)
                                    .containerRelativeFrame(
                                        .horizontal,
                                        count: 7,
                                        span: 6,
                                        spacing: ZoomDemoLayout.pageSpacing
                                    )
                                    .frame(height: min(max(proxy.size.height * 0.68, 320), 520))
                                    .id(card.id)
                                    .overlay {
                                        IOS17MixedTransitionAnchor(cardID: card.id, registry: registry)
                                            .allowsHitTesting(false)
                                    }
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.vertical, 24)
                    }
                    .safeAreaPadding(.horizontal, ZoomDemoLayout.pageSideInset)
                    .scrollIndicators(.hidden)
                    .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
                    .scrollPosition(id: $scrollPosition)

                    IOS17MixedIndicator(
                        cards: cards,
                        currentCardID: store.currentCardID,
                        onSelect: { cardID in
                            store.currentCardID = cardID
                            scrollPosition = cardID
                        }
                    )
                    .padding(.bottom, ZoomDemoLayout.pageControlBottomInset)
                }
            }
            .simultaneousGesture(
                DragGesture(minimumDistance: 22)
                    .onEnded { value in
                        if value.translation.height > 120, abs(value.translation.height) > abs(value.translation.width) {
                            onRequestDismiss()
                        }
                    }
            )
            .onAppear {
                scrollPosition = store.currentCardID
            }
            .onChange(of: scrollPosition) { _, newValue in
                if let newValue {
                    store.currentCardID = newValue
                }
            }
            .onChange(of: store.currentCardID) { _, newValue in
                guard scrollPosition == nil else { return }
                scrollPosition = newValue
            }
        }
    }
}

@available(iOS 17.0, *)
private struct IOS17MixedIndicator: View {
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

@available(iOS 17.0, *)
private struct IOS17MixedCardView: View {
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

@available(iOS 17.0, *)
private struct IOS17MixedTransitionAnchor: UIViewRepresentable {
    let cardID: UUID
    let registry: IOS17MixedTransitionRegistry

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
        DispatchQueue.main.async {
            registry.register(view, for: cardID)
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            registry.register(uiView, for: cardID)
        }
    }
}
