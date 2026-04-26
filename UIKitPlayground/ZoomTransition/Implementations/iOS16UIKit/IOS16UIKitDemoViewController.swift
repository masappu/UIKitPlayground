import UIKit

enum IOS16UIKitDemoLauncher {
    static func makeEntryViewController(cards: [ZoomDemoCard]) -> UIViewController {
        let listViewController = IOS16UIKitListViewController(cards: cards)
        let navigationController = UINavigationController(rootViewController: listViewController)
        navigationController.modalPresentationStyle = .fullScreen
        return navigationController
    }
}

private final class IOS16UIKitListViewController: UIViewController {
    private let cards: [ZoomDemoCard]
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())

    init(cards: [ZoomDemoCard]) {
        self.cards = cards
        super.init(nibName: nil, bundle: nil)
        title = "iOS16+ UIKit"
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

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ZoomDemoCardCell.self, forCellWithReuseIdentifier: ZoomDemoCardCell.reuseIdentifier)
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(ZoomDemoLayout.compactCardHeight)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(ZoomDemoLayout.compactCardHeight)
        )
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: groupSize,
            subitem: item,
            count: 2
        )
        group.interItemSpacing = .fixed(ZoomDemoLayout.gridSpacing)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = ZoomDemoLayout.gridSpacing
        section.contentInsets = NSDirectionalEdgeInsets(
            top: ZoomDemoLayout.gridInsets.top,
            leading: ZoomDemoLayout.gridInsets.left,
            bottom: ZoomDemoLayout.gridInsets.bottom,
            trailing: ZoomDemoLayout.gridInsets.right
        )
        return UICollectionViewCompositionalLayout(section: section)
    }
}

extension IOS16UIKitListViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        cards.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ZoomDemoCardCell.reuseIdentifier,
            for: indexPath
        ) as? ZoomDemoCardCell else {
            return UICollectionViewCell()
        }

        cell.configure(card: cards[indexPath.item], emphasis: .compact)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let selectedCard = cards[indexPath.item]
        let detailViewController = IOS16UIKitDetailViewController(cards: cards, initialCardID: selectedCard.id)
        let transitionController = ZoomDemoModalTransitionController(
            sourceProvider: self,
            destinationProvider: detailViewController,
            currentCardIDProvider: { [weak detailViewController] in
                detailViewController?.currentCardID ?? selectedCard.id
            }
        )

        detailViewController.modalPresentationStyle = .custom
        detailViewController.transitioningDelegate = transitionController
        detailViewController.transitionController = transitionController

        present(detailViewController, animated: true)
    }
}

extension IOS16UIKitListViewController: ZoomDemoTransitionSourceProviding {
    func prepareTransitionSource(for cardID: UUID) {
        guard let index = cards.firstIndex(where: { $0.id == cardID }) else { return }
        collectionView.scrollToItem(at: IndexPath(item: index, section: 0), at: .centeredVertically, animated: false)
        collectionView.layoutIfNeeded()
    }

    func transitionSourceView(for cardID: UUID) -> UIView? {
        guard let index = cards.firstIndex(where: { $0.id == cardID }) else { return nil }
        let indexPath = IndexPath(item: index, section: 0)
        guard let cell = collectionView.cellForItem(at: indexPath) as? ZoomDemoCardCell else {
            return nil
        }
        return cell.cardView
    }
}

private final class IOS16UIKitDetailViewController: UIViewController {
    private let cards: [ZoomDemoCard]
    private(set) var currentCardID: UUID
    var transitionController: ZoomDemoModalTransitionController?

    private let backgroundView = UIView()
    private let pageControl = UIPageControl()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private var initialScrollApplied = false

    init(cards: [ZoomDemoCard], initialCardID: UUID) {
        self.cards = cards
        self.currentCardID = initialCardID
        super.init(nibName: nil, bundle: nil)
        modalPresentationCapturesStatusBarAppearance = true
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

        backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.92)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false

        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.decelerationRate = .fast
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ZoomDemoCardCell.self, forCellWithReuseIdentifier: ZoomDemoCardCell.reuseIdentifier)
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        pageControl.numberOfPages = cards.count
        pageControl.currentPage = currentIndex
        pageControl.currentPageIndicatorTintColor = .white
        pageControl.pageIndicatorTintColor = UIColor.white.withAlphaComponent(0.28)
        pageControl.addTarget(self, action: #selector(pageControlChanged), for: .valueChanged)
        pageControl.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(backgroundView)
        view.addSubview(collectionView)
        view.addSubview(pageControl)

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: pageControl.topAnchor, constant: -18),

            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -ZoomDemoLayout.pageControlBottomInset),
        ])

        let backgroundTapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        backgroundTapGesture.delegate = self
        view.addGestureRecognizer(backgroundTapGesture)

        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleDismissPan(_:)))
        panGesture.delegate = self
        view.addGestureRecognizer(panGesture)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.itemSize = ZoomDemoLayout.detailCardSize(for: view.bounds.inset(by: view.safeAreaInsets))
        }
        if !initialScrollApplied {
            scrollToCurrentCard(animated: false)
            initialScrollApplied = true
        }
    }

    private var currentIndex: Int {
        cards.firstIndex(where: { $0.id == currentCardID }) ?? 0
    }

    private func makeLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = ZoomDemoLayout.pageSpacing
        layout.sectionInset = UIEdgeInsets(
            top: 24,
            left: ZoomDemoLayout.pageSideInset,
            bottom: 24,
            right: ZoomDemoLayout.pageSideInset
        )
        layout.itemSize = ZoomDemoLayout.detailCardSize(for: view.bounds.inset(by: view.safeAreaInsets))
        return layout
    }

    private func scrollToCurrentCard(animated: Bool) {
        guard let index = cards.firstIndex(where: { $0.id == currentCardID }) else { return }
        let indexPath = IndexPath(item: index, section: 0)
        collectionView.collectionViewLayout.invalidateLayout()
        collectionView.layoutIfNeeded()
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: animated)
        pageControl.currentPage = index
    }

    private func updateCurrentCardIDFromScrollPosition() {
        let visibleRect = CGRect(origin: collectionView.contentOffset, size: collectionView.bounds.size)
        let visibleCenter = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        guard let indexPath = collectionView.indexPathForItem(at: visibleCenter) else { return }
        currentCardID = cards[indexPath.item].id
        pageControl.currentPage = indexPath.item
    }

    @objc private func backgroundTapped() {
        dismiss(animated: true)
    }

    @objc private func pageControlChanged() {
        currentCardID = cards[pageControl.currentPage].id
        scrollToCurrentCard(animated: true)
    }

    @objc private func handleDismissPan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        let verticalAmount = max(translation.y, 0)
        let progress = min(verticalAmount / 220, 1)

        guard abs(translation.y) > abs(translation.x) else {
            if gesture.state == .ended || gesture.state == .cancelled {
                resetDragPresentation()
            }
            return
        }

        switch gesture.state {
        case .changed:
            let scale = 1 - (progress * 0.04)
            collectionView.transform = CGAffineTransform(translationX: 0, y: verticalAmount * 0.78)
                .scaledBy(x: scale, y: scale)
            pageControl.alpha = 1 - progress * 1.4
            backgroundView.alpha = 0.92 - progress * 0.4
        case .ended:
            if verticalAmount > 120 {
                collectionView.transform = .identity
                pageControl.alpha = 1
                backgroundView.alpha = 0.92
                dismiss(animated: true)
            } else {
                resetDragPresentation()
            }
        case .cancelled, .failed:
            resetDragPresentation()
        default:
            break
        }
    }

    private func resetDragPresentation() {
        UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut]) {
            self.collectionView.transform = .identity
            self.pageControl.alpha = 1
            self.backgroundView.alpha = 0.92
        }
    }
}

extension IOS16UIKitDetailViewController: UICollectionViewDataSource, UICollectionViewDelegate, UIScrollViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        cards.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ZoomDemoCardCell.reuseIdentifier,
            for: indexPath
        ) as? ZoomDemoCardCell else {
            return UICollectionViewCell()
        }

        cell.configure(card: cards[indexPath.item], emphasis: .expanded)
        return cell
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        updateCurrentCardIDFromScrollPosition()
    }

    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        updateCurrentCardIDFromScrollPosition()
    }

    func scrollViewWillEndDragging(
        _ scrollView: UIScrollView,
        withVelocity velocity: CGPoint,
        targetContentOffset: UnsafeMutablePointer<CGPoint>
    ) {
        guard let flowLayout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else { return }

        let itemWidth = flowLayout.itemSize.width + flowLayout.minimumLineSpacing
        let proposedX = targetContentOffset.pointee.x + flowLayout.sectionInset.left
        let nearestIndex = round(proposedX / itemWidth)
        targetContentOffset.pointee.x = nearestIndex * itemWidth - flowLayout.sectionInset.left
    }
}

extension IOS16UIKitDetailViewController: ZoomDemoTransitionSourceProviding {
    func prepareTransitionSource(for cardID: UUID) {
        currentCardID = cardID
        scrollToCurrentCard(animated: false)
        collectionView.layoutIfNeeded()
    }

    func transitionSourceView(for cardID: UUID) -> UIView? {
        guard let index = cards.firstIndex(where: { $0.id == cardID }) else { return nil }
        let indexPath = IndexPath(item: index, section: 0)
        guard let cell = collectionView.cellForItem(at: indexPath) as? ZoomDemoCardCell else {
            return nil
        }
        return cell.cardView
    }
}

extension IOS16UIKitDetailViewController: UIGestureRecognizerDelegate {
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let panGesture = gestureRecognizer as? UIPanGestureRecognizer {
            let velocity = panGesture.velocity(in: view)
            return abs(velocity.y) > abs(velocity.x)
        }
        return true
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        let location = touch.location(in: collectionView)
        if collectionView.indexPathForItem(at: location) != nil {
            return false
        }
        return true
    }
}
