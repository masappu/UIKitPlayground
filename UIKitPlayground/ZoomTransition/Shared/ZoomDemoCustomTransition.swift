import UIKit

final class ZoomDemoModalTransitionController: NSObject, UIViewControllerTransitioningDelegate {
    private weak var sourceProvider: ZoomDemoTransitionSourceProviding?
    private weak var destinationProvider: ZoomDemoTransitionSourceProviding?
    private let currentCardIDProvider: () -> UUID

    init(
        sourceProvider: ZoomDemoTransitionSourceProviding,
        destinationProvider: ZoomDemoTransitionSourceProviding,
        currentCardIDProvider: @escaping () -> UUID
    ) {
        self.sourceProvider = sourceProvider
        self.destinationProvider = destinationProvider
        self.currentCardIDProvider = currentCardIDProvider
    }

    func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> (any UIViewControllerAnimatedTransitioning)? {
        ZoomDemoZoomAnimator(
            isPresenting: true,
            currentCardIDProvider: currentCardIDProvider,
            originProvider: sourceProvider,
            targetProvider: destinationProvider
        )
    }

    func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        ZoomDemoZoomAnimator(
            isPresenting: false,
            currentCardIDProvider: currentCardIDProvider,
            originProvider: destinationProvider,
            targetProvider: sourceProvider
        )
    }
}

private final class ZoomDemoZoomAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    private let isPresenting: Bool
    private let currentCardIDProvider: () -> UUID
    private weak var originProvider: ZoomDemoTransitionSourceProviding?
    private weak var targetProvider: ZoomDemoTransitionSourceProviding?

    init(
        isPresenting: Bool,
        currentCardIDProvider: @escaping () -> UUID,
        originProvider: ZoomDemoTransitionSourceProviding?,
        targetProvider: ZoomDemoTransitionSourceProviding?
    ) {
        self.isPresenting = isPresenting
        self.currentCardIDProvider = currentCardIDProvider
        self.originProvider = originProvider
        self.targetProvider = targetProvider
    }

    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        0.56
    }

    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        let duration = transitionDuration(using: transitionContext)
        let containerView = transitionContext.containerView
        let cardID = currentCardIDProvider()

        guard
            let fromView = transitionContext.view(forKey: .from),
            let toView = transitionContext.view(forKey: .to)
        else {
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
            return
        }

        if isPresenting {
            toView.frame = transitionContext.finalFrame(for: transitionContext.viewController(forKey: .to)!)
            toView.alpha = 0
            containerView.addSubview(toView)
        } else {
            toView.frame = transitionContext.finalFrame(for: transitionContext.viewController(forKey: .to)!)
            containerView.insertSubview(toView, belowSubview: fromView)
        }

        containerView.layoutIfNeeded()
        fromView.layoutIfNeeded()
        toView.layoutIfNeeded()

        originProvider?.prepareTransitionSource(for: cardID)
        targetProvider?.prepareTransitionSource(for: cardID)

        guard
            let originView = originProvider?.transitionSourceView(for: cardID),
            let targetView = targetProvider?.transitionSourceView(for: cardID),
            let snapshotView = originView.snapshotView(afterScreenUpdates: false)
        else {
            let animatedView = isPresenting ? toView : fromView
            UIView.animate(withDuration: duration, delay: 0, options: [.curveEaseInOut]) {
                animatedView.alpha = self.isPresenting ? 1 : 0
            } completion: { _ in
                let completed = !transitionContext.transitionWasCancelled
                transitionContext.completeTransition(completed)
            }
            return
        }

        let originFrame = originView.convert(originView.bounds, to: containerView)
        let targetFrame = targetView.convert(targetView.bounds, to: containerView)

        snapshotView.frame = originFrame
        snapshotView.layer.cornerRadius = originView.layer.cornerRadius
        snapshotView.layer.cornerCurve = .continuous
        snapshotView.layer.masksToBounds = true

        originView.isHidden = true
        targetView.isHidden = true
        containerView.addSubview(snapshotView)

        if isPresenting {
            toView.alpha = 0
        }

        let animator = UIViewPropertyAnimator(duration: duration, dampingRatio: 0.9) {
            snapshotView.frame = targetFrame
            snapshotView.layer.cornerRadius = targetView.layer.cornerRadius

            if self.isPresenting {
                toView.alpha = 1
                fromView.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
                fromView.alpha = 0.88
            } else {
                fromView.alpha = 0
                toView.transform = .identity
                toView.alpha = 1
            }
        }

        animator.addCompletion { _ in
            originView.isHidden = false
            targetView.isHidden = false
            snapshotView.removeFromSuperview()
            fromView.transform = .identity
            fromView.alpha = 1
            toView.alpha = 1
            let completed = !transitionContext.transitionWasCancelled
            transitionContext.completeTransition(completed)
        }

        animator.startAnimation()
    }
}
