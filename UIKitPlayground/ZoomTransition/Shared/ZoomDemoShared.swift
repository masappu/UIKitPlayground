import SwiftUI
import UIKit

struct ZoomDemoCard: Identifiable, Hashable {
    struct Palette: Hashable {
        let topColor: UIColor
        let bottomColor: UIColor
        let accentColor: UIColor
    }

    let id: UUID
    let title: String
    let subtitle: String
    let symbolName: String
    let palette: Palette
}

enum ZoomDemoData {
    static func makeCards() -> [ZoomDemoCard] {
        [
            ZoomDemoCard(
                id: UUID(),
                title: "Northern Lights",
                subtitle: "A compact travel pack with layered gradients.",
                symbolName: "sparkles",
                palette: .init(
                    topColor: .init(hex: 0x1B3A7A),
                    bottomColor: .init(hex: 0x111827),
                    accentColor: .init(hex: 0x7DD3FC)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Citrus Note",
                subtitle: "Balanced warm highlights for bright compositions.",
                symbolName: "sun.max.fill",
                palette: .init(
                    topColor: .init(hex: 0xF59E0B),
                    bottomColor: .init(hex: 0xB45309),
                    accentColor: .init(hex: 0xFDE68A)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Ocean Depth",
                subtitle: "Deep navy and teal pairing for dense content.",
                symbolName: "water.waves",
                palette: .init(
                    topColor: .init(hex: 0x0F766E),
                    bottomColor: .init(hex: 0x134E4A),
                    accentColor: .init(hex: 0x99F6E4)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Rose Archive",
                subtitle: "Soft red contrast for editorial style cards.",
                symbolName: "book.closed.fill",
                palette: .init(
                    topColor: .init(hex: 0xBE123C),
                    bottomColor: .init(hex: 0x4C0519),
                    accentColor: .init(hex: 0xFDA4AF)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Signal Grid",
                subtitle: "Sharp blue interface tones for technical screens.",
                symbolName: "dot.radiowaves.left.and.right",
                palette: .init(
                    topColor: .init(hex: 0x2563EB),
                    bottomColor: .init(hex: 0x172554),
                    accentColor: .init(hex: 0xBFDBFE)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Forest Manual",
                subtitle: "Muted green palette with a softer material finish.",
                symbolName: "leaf.fill",
                palette: .init(
                    topColor: .init(hex: 0x15803D),
                    bottomColor: .init(hex: 0x14532D),
                    accentColor: .init(hex: 0xBBF7D0)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Midnight Tape",
                subtitle: "High-contrast purples with a subtle neon edge.",
                symbolName: "music.note.list",
                palette: .init(
                    topColor: .init(hex: 0x7C3AED),
                    bottomColor: .init(hex: 0x2E1065),
                    accentColor: .init(hex: 0xDDD6FE)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Terracotta",
                subtitle: "Earth-toned accenting for tactile visual rhythm.",
                symbolName: "square.stack.3d.down.right.fill",
                palette: .init(
                    topColor: .init(hex: 0xC2410C),
                    bottomColor: .init(hex: 0x7C2D12),
                    accentColor: .init(hex: 0xFDBA74)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Polar Frame",
                subtitle: "Cool monochrome card for utility-first layouts.",
                symbolName: "snowflake",
                palette: .init(
                    topColor: .init(hex: 0x475569),
                    bottomColor: .init(hex: 0x0F172A),
                    accentColor: .init(hex: 0xCBD5E1)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Studio Lamp",
                subtitle: "Warm light over dark surface for promo-style cards.",
                symbolName: "lamp.desk.fill",
                palette: .init(
                    topColor: .init(hex: 0xD97706),
                    bottomColor: .init(hex: 0x451A03),
                    accentColor: .init(hex: 0xFCD34D)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Cobalt Pulse",
                subtitle: "Electric blue depth tuned for motion-heavy demos.",
                symbolName: "bolt.fill",
                palette: .init(
                    topColor: .init(hex: 0x0891B2),
                    bottomColor: .init(hex: 0x082F49),
                    accentColor: .init(hex: 0xA5F3FC)
                )
            ),
            ZoomDemoCard(
                id: UUID(),
                title: "Paper Cut",
                subtitle: "Soft neutral finish with a crisp accent stripe.",
                symbolName: "scissors",
                palette: .init(
                    topColor: .init(hex: 0xA16207),
                    bottomColor: .init(hex: 0x44403C),
                    accentColor: .init(hex: 0xFDE68A)
                )
            ),
        ]
    }
}

enum ZoomDemoLayout {
    static let gridSpacing: CGFloat = 16
    static let gridInsets = UIEdgeInsets(top: 20, left: 20, bottom: 28, right: 20)
    static let pageSpacing: CGFloat = 16
    static let pageSideInset: CGFloat = 28
    static let pageControlBottomInset: CGFloat = 26
    static let compactCardHeight: CGFloat = 196

    static func detailCardSize(for bounds: CGRect) -> CGSize {
        let width = bounds.width - (pageSideInset * 2) - 22
        let height = min(bounds.height * 0.68, 520)
        return CGSize(width: max(width, 240), height: max(height, 320))
    }
}

extension UIColor {
    convenience init(hex: Int) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: 1)
    }

    var swiftUIColor: Color {
        Color(uiColor: self)
    }
}

enum ZoomDemoCardEmphasis {
    case compact
    case expanded
}

final class ZoomDemoCardView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let accentBar = UIView()
    private let badgeLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let iconContainer = UIView()
    private let iconImageView = UIImageView()
    private let textStack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    func configure(card: ZoomDemoCard, emphasis: ZoomDemoCardEmphasis) {
        gradientLayer.colors = [
            card.palette.topColor.cgColor,
            card.palette.bottomColor.cgColor,
        ]
        accentBar.backgroundColor = card.palette.accentColor
        badgeLabel.text = emphasis == .compact ? "CARD" : "FEATURED CARD"
        titleLabel.text = card.title
        subtitleLabel.text = card.subtitle
        iconImageView.image = UIImage(systemName: card.symbolName)
        iconImageView.tintColor = card.palette.accentColor

        switch emphasis {
        case .compact:
            titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
            subtitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
            badgeLabel.font = .monospacedSystemFont(ofSize: 11, weight: .semibold)
            iconContainer.transform = .identity
        case .expanded:
            titleLabel.font = .systemFont(ofSize: 32, weight: .bold)
            subtitleLabel.font = .systemFont(ofSize: 16, weight: .medium)
            badgeLabel.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
            iconContainer.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
        }
    }

    private func setup() {
        layer.cornerRadius = 28
        layer.cornerCurve = .continuous
        layer.masksToBounds = true

        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(gradientLayer, at: 0)

        let overlayLayer = CAGradientLayer()
        overlayLayer.colors = [
            UIColor.white.withAlphaComponent(0.14).cgColor,
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.14).cgColor,
        ]
        overlayLayer.startPoint = CGPoint(x: 0, y: 0)
        overlayLayer.endPoint = CGPoint(x: 1, y: 1)
        overlayLayer.frame = bounds
        overlayLayer.needsDisplayOnBoundsChange = true
        layer.insertSublayer(overlayLayer, above: gradientLayer)

        accentBar.layer.cornerRadius = 2
        accentBar.translatesAutoresizingMaskIntoConstraints = false

        badgeLabel.textColor = .white.withAlphaComponent(0.72)
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.textColor = .white
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.textColor = .white.withAlphaComponent(0.9)
        subtitleLabel.numberOfLines = 3
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        iconContainer.backgroundColor = UIColor.white.withAlphaComponent(0.14)
        iconContainer.layer.cornerRadius = 20
        iconContainer.layer.cornerCurve = .continuous
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false

        textStack.axis = .vertical
        textStack.spacing = 10
        textStack.alignment = .leading
        textStack.translatesAutoresizingMaskIntoConstraints = false

        textStack.addArrangedSubview(badgeLabel)
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(subtitleLabel)

        addSubview(accentBar)
        addSubview(iconContainer)
        addSubview(textStack)
        iconContainer.addSubview(iconImageView)

        NSLayoutConstraint.activate([
            accentBar.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            accentBar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            accentBar.widthAnchor.constraint(equalToConstant: 42),
            accentBar.heightAnchor.constraint(equalToConstant: 4),

            iconContainer.topAnchor.constraint(equalTo: topAnchor, constant: 22),
            iconContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -22),
            iconContainer.widthAnchor.constraint(equalToConstant: 64),
            iconContainer.heightAnchor.constraint(equalToConstant: 64),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 28),
            iconImageView.heightAnchor.constraint(equalToConstant: 28),

            textStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            textStack.trailingAnchor.constraint(lessThanOrEqualTo: iconContainer.leadingAnchor, constant: -18),
            textStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
        ])
    }
}

final class ZoomDemoCardCell: UICollectionViewCell {
    static let reuseIdentifier = "ZoomDemoCardCell"

    let cardView = ZoomDemoCardView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(cardView)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(card: ZoomDemoCard, emphasis: ZoomDemoCardEmphasis) {
        cardView.configure(card: card, emphasis: emphasis)
    }
}

protocol ZoomDemoTransitionSourceProviding: AnyObject {
    func prepareTransitionSource(for cardID: UUID)
    func transitionSourceView(for cardID: UUID) -> UIView?
}

