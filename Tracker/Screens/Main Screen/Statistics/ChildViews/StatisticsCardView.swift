import UIKit

final class StatisticsCardView: UIView {

    // MARK: - UI Elements
    private lazy var contentStackView = UIStackView()
    private lazy var counterLabel = UILabel()
    private lazy var titleLabel = UILabel()

    // MARK: - Data
    private let gradientBorderLayer = CAGradientLayer()
    private let borderMaskLayer = CAShapeLayer()

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)

        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle
    override func layoutSubviews() {
        super.layoutSubviews()

        updateGradientBorderLayout()
    }

    // MARK: - UI Setup
    private func setupView() {
        heightAnchor.constraint(equalToConstant: 90).isActive = true
        layer.cornerRadius = 16

        setupGradientBorder()
        setupContentStackView()
        setupCounterLabel()
        setupTitleLabel()
    }

    private func setupGradientBorder() {
        gradientBorderLayer.colors = [
            UIColor(resource: .ypGradientColor1).cgColor,
            UIColor(resource: .ypGradientColor2).cgColor,
            UIColor(resource: .ypGradientColor3).cgColor,
        ]
        gradientBorderLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientBorderLayer.endPoint = CGPoint(x: 1, y: 0.5)

        borderMaskLayer.fillColor = UIColor.clear.cgColor
        borderMaskLayer.strokeColor = UIColor.black.cgColor
        borderMaskLayer.lineWidth = 1

        gradientBorderLayer.mask = borderMaskLayer
        layer.addSublayer(gradientBorderLayer)
    }

    private func setupContentStackView() {
        contentStackView.axis = .vertical
        contentStackView.alignment = .leading
        contentStackView.distribution = .equalCentering

        addSubview(contentStackView)
        contentStackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(
                equalTo: topAnchor,
                constant: 12
            ),
            contentStackView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: 12
            ),
            contentStackView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -12
            ),
            contentStackView.bottomAnchor.constraint(
                equalTo: bottomAnchor,
                constant: -12
            ),
        ])
    }

    private func setupCounterLabel() {
        counterLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        counterLabel.textColor = .ypBlack

        contentStackView.addArrangedSubview(counterLabel)
    }

    private func setupTitleLabel() {
        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .ypBlack

        contentStackView.addArrangedSubview(titleLabel)
    }

    // MARK: - Public Methods
    func configure(with model: StatisticsCard) {
        counterLabel.text = model.counterText
        titleLabel.text = model.titleText
    }

    // MARK: - Helpers
    private func updateGradientBorderLayout() {
        let lineWidth: CGFloat = 1
        let inset = lineWidth / 2

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        gradientBorderLayer.frame = bounds
        borderMaskLayer.path = UIBezierPath(
            roundedRect: bounds.insetBy(dx: inset, dy: inset),
            cornerRadius: layer.cornerRadius - inset
        ).cgPath

        CATransaction.commit()
    }
}
