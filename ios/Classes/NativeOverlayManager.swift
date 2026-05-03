import UIKit
import Flutter

/// Manages the native floating overlay window on iOS.
/// Provides full parity with the Android NativeOverlayManager, including:
/// - All styling parameters (colors, radius, shape, padding, fonts)
/// - Entrance / exit animations
/// - Draggable overlays with a drag-to-dismiss zone
/// - Auto-dismiss timers with linear or circular progress bars
/// - Event forwarding through FlutterEventSink
class NativeOverlayManager {

    // MARK: - Properties

    weak var eventSink: FlutterEventSink?

    private var overlayWindow: UIWindow?
    private var dismissTimer: Timer?
    private var progressView: UIView?
    private var progressWidthConstraint: NSLayoutConstraint?
    private var progressAnimator: UIViewPropertyAnimator?
    private var circularProgressLayer: CAShapeLayer?
    private var currentPosition: String = "top"

    // Drag support
    private var panGestureRecognizer: UIPanGestureRecognizer?
    private var dismissZoneView: UIView?
    private var initialCenter: CGPoint = .zero

    // MARK: - Public API

    func showOverlay(
        title: String?,
        content: String?,
        buttonText: String?,
        customImageBytes: FlutterStandardTypedData?,
        backgroundColor: Int,
        titleColor: Int,
        textColor: Int,
        buttonBgColor: Int,
        buttonTextColor: Int,
        borderRadius: Double,
        position: String,
        xOffset: Int,
        yOffset: Int,
        showButton: Bool,
        shape: String,
        width: Double?,
        height: Double?,
        titleFontSize: Double,
        contentFontSize: Double,
        buttonFontSize: Double,
        avatarBytes: FlutterStandardTypedData?,
        avatarSize: Double,
        avatarBorderRadius: Double,
        paddingLeft: Double,
        paddingTop: Double,
        paddingRight: Double,
        paddingBottom: Double,
        isDraggable: Bool,
        durationMs: Int?,
        showProgressBar: Bool,
        progressBarColor: Int,
        progressBarHeight: Double
    ) {
        // Dismiss existing overlay without animation
        hideOverlay(instant: true)
        self.currentPosition = position

        DispatchQueue.main.async {
            self.buildAndShowOverlay(
                title: title,
                content: content,
                buttonText: buttonText,
                customImageBytes: customImageBytes,
                backgroundColor: backgroundColor,
                titleColor: titleColor,
                textColor: textColor,
                buttonBgColor: buttonBgColor,
                buttonTextColor: buttonTextColor,
                borderRadius: borderRadius,
                position: position,
                xOffset: xOffset,
                yOffset: yOffset,
                showButton: showButton,
                shape: shape,
                width: width,
                height: height,
                titleFontSize: titleFontSize,
                contentFontSize: contentFontSize,
                buttonFontSize: buttonFontSize,
                avatarBytes: avatarBytes,
                avatarSize: avatarSize,
                avatarBorderRadius: avatarBorderRadius,
                paddingLeft: paddingLeft,
                paddingTop: paddingTop,
                paddingRight: paddingRight,
                paddingBottom: paddingBottom,
                isDraggable: isDraggable,
                durationMs: durationMs,
                showProgressBar: showProgressBar,
                progressBarColor: progressBarColor,
                progressBarHeight: progressBarHeight
            )
        }
    }

    func hideOverlay(instant: Bool = false) {
        dismissTimer?.invalidate()
        dismissTimer = nil
        progressAnimator?.stopAnimation(true)
        progressAnimator = nil
        circularProgressLayer?.removeAllAnimations()

        guard let window = overlayWindow else { return }

        if instant {
            window.isHidden = true
            self.overlayWindow = nil
            return
        }

        let targetY: CGFloat
        switch currentPosition {
        case "bottom", "bottomLeft", "bottomRight": targetY = 60
        default: targetY = -60
        }

        UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn, animations: {
            window.alpha = 0
            window.transform = CGAffineTransform(translationX: 0, y: targetY)
        }, completion: { _ in
            window.isHidden = true
            self.overlayWindow = nil
        })
    }

    // MARK: - Private builder

    private func buildAndShowOverlay(
        title: String?,
        content: String?,
        buttonText: String?,
        customImageBytes: FlutterStandardTypedData?,
        backgroundColor: Int,
        titleColor: Int,
        textColor: Int,
        buttonBgColor: Int,
        buttonTextColor: Int,
        borderRadius: Double,
        position: String,
        xOffset: Int,
        yOffset: Int,
        showButton: Bool,
        shape: String,
        width: Double?,
        height: Double?,
        titleFontSize: Double,
        contentFontSize: Double,
        buttonFontSize: Double,
        avatarBytes: FlutterStandardTypedData?,
        avatarSize: Double,
        avatarBorderRadius: Double,
        paddingLeft: Double,
        paddingTop: Double,
        paddingRight: Double,
        paddingBottom: Double,
        isDraggable: Bool,
        durationMs: Int?,
        showProgressBar: Bool,
        progressBarColor: Int,
        progressBarHeight: Double
    ) {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }

        let screenBounds = scene.coordinateSpace.bounds
        let isCircle = shape == "circle"

        // --- Card container ---
        let cardView = UIView()
        cardView.clipsToBounds = true

        // Background
        cardView.backgroundColor = uiColor(from: backgroundColor)

        // Corner radius
        let effectiveRadius: CGFloat
        if isCircle {
            let minDim = min(width ?? 80, height ?? 80)
            effectiveRadius = CGFloat(minDim / 2.0)
        } else if shape == "square" {
            effectiveRadius = 0
        } else {
            effectiveRadius = CGFloat(borderRadius)
        }
        cardView.layer.cornerRadius = effectiveRadius

        // Shadow
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.25
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.shadowRadius = 8
        cardView.layer.masksToBounds = false

        // Thin white stroke
        cardView.layer.borderWidth = 0.5
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor

        // --- Content ---
        let shouldCenter = (content == nil || content!.isEmpty) && !showButton && avatarBytes == nil || isCircle

        if let imgData = customImageBytes {
            // Full-bleed image
            let imageView = UIImageView(image: UIImage(data: imgData.data))
            imageView.contentMode = .scaleAspectFill
            imageView.translatesAutoresizingMaskIntoConstraints = false
            cardView.addSubview(imageView)
            NSLayoutConstraint.activate([
                imageView.topAnchor.constraint(equalTo: cardView.topAnchor),
                imageView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),
                imageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            ])
        } else {
            let contentStack = UIStackView()
            contentStack.axis = .horizontal
            contentStack.alignment = shouldCenter ? .center : .center
            contentStack.spacing = 10
            contentStack.translatesAutoresizingMaskIntoConstraints = false
            contentStack.layoutMargins = UIEdgeInsets(top: CGFloat(paddingTop), left: CGFloat(paddingLeft), bottom: CGFloat(paddingBottom), right: CGFloat(paddingRight))
            contentStack.isLayoutMarginsRelativeArrangement = true
            cardView.addSubview(contentStack)

            NSLayoutConstraint.activate([
                contentStack.topAnchor.constraint(equalTo: cardView.topAnchor),
                contentStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),
                contentStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
                contentStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            ])

            // Avatar
            if let avData = avatarBytes, let avImage = UIImage(data: avData.data) {
                let avSize = CGFloat(avatarSize)
                let avatarView = UIImageView(image: avImage)
                avatarView.contentMode = .scaleAspectFill
                avatarView.layer.cornerRadius = CGFloat(avatarBorderRadius)
                avatarView.clipsToBounds = true
                avatarView.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    avatarView.widthAnchor.constraint(equalToConstant: avSize),
                    avatarView.heightAnchor.constraint(equalToConstant: avSize),
                ])
                contentStack.addArrangedSubview(avatarView)
            }

            // Text container
            let textStack = UIStackView()
            textStack.axis = .vertical
            textStack.spacing = 2
            textStack.alignment = shouldCenter ? .center : .leading

            if let t = title, !t.isEmpty {
                let titleLabel = UILabel()
                titleLabel.text = t
                titleLabel.textColor = uiColor(from: titleColor)
                titleLabel.font = UIFont.boldSystemFont(ofSize: CGFloat(titleFontSize))
                titleLabel.textAlignment = shouldCenter ? .center : .left
                titleLabel.numberOfLines = 0
                textStack.addArrangedSubview(titleLabel)
            }

            if let c = content, !c.isEmpty {
                let contentLabel = UILabel()
                contentLabel.text = c
                contentLabel.textColor = uiColor(from: textColor)
                contentLabel.font = UIFont.systemFont(ofSize: CGFloat(contentFontSize))
                contentLabel.textAlignment = shouldCenter ? .center : .left
                contentLabel.numberOfLines = 0
                textStack.addArrangedSubview(contentLabel)
            }

            contentStack.addArrangedSubview(textStack)

            // Button
            if showButton, let btnText = buttonText {
                let btn = UIButton(type: .custom)
                btn.setTitle(btnText, for: .normal)
                btn.setTitleColor(uiColor(from: buttonTextColor), for: .normal)
                btn.titleLabel?.font = UIFont.systemFont(ofSize: CGFloat(buttonFontSize), weight: .medium)
                btn.backgroundColor = uiColor(from: buttonBgColor)
                btn.layer.cornerRadius = effectiveRadius / 2
                btn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
                btn.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
                contentStack.addArrangedSubview(btn)
            }
        }

        // --- Progress bar / ring ---
        if let durationMs = durationMs, showProgressBar {
            if isCircle {
                addCircularProgress(to: cardView, color: uiColor(from: progressBarColor), strokeWidth: CGFloat(progressBarHeight), durationSeconds: Double(durationMs) / 1000.0)
            } else {
                addLinearProgress(to: cardView, color: uiColor(from: progressBarColor), barHeight: CGFloat(progressBarHeight), durationSeconds: Double(durationMs) / 1000.0)
            }
        }

        // --- Window sizing ---
        let cardWidth: CGFloat
        let cardHeight: CGFloat

        if let w = width, let h = height {
            cardWidth = CGFloat(w)
            cardHeight = CGFloat(h)
        } else if let w = width {
            cardWidth = CGFloat(w)
            cardHeight = UIView.layoutFittingCompressedSize.height
        } else {
            cardWidth = min(screenBounds.width - 40, 320)
            cardHeight = UIView.layoutFittingCompressedSize.height
        }

        cardView.translatesAutoresizingMaskIntoConstraints = false

        // --- Window ---
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .statusBar + 1
        window.backgroundColor = .clear
        window.isUserInteractionEnabled = true

        let rootVC = PassthroughViewController()
        rootVC.view.backgroundColor = .clear
        window.rootViewController = rootVC
        window.makeKeyAndVisible()

        rootVC.view.addSubview(cardView)

        // Size constraints
        var sizeConstraints: [NSLayoutConstraint] = []
        sizeConstraints.append(cardView.widthAnchor.constraint(equalToConstant: cardWidth))
        if let h = height {
            sizeConstraints.append(cardView.heightAnchor.constraint(equalToConstant: CGFloat(h)))
        }
        NSLayoutConstraint.activate(sizeConstraints)

        // Position
        positionCard(cardView, in: rootVC.view, position: position, xOffset: CGFloat(xOffset), yOffset: CGFloat(yOffset))

        // Store
        self.overlayWindow = window

        // Tap event (non-draggable)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onCardTapped))
        cardView.addGestureRecognizer(tapGesture)

        // Drag support
        if isDraggable {
            let pan = UIPanGestureRecognizer(target: self, action: #selector(onPan(_:)))
            cardView.addGestureRecognizer(pan)
            self.panGestureRecognizer = pan
        }

        // --- Entrance animation ---
        let startOffset: CGFloat
        switch position {
        case "bottom", "bottomLeft", "bottomRight": startOffset = 60
        default: startOffset = -60
        }

        cardView.alpha = 0
        cardView.transform = CGAffineTransform(translationX: 0, y: startOffset)

        UIView.animate(
            withDuration: 0.45,
            delay: 0,
            usingSpringWithDamping: 0.72,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut,
            animations: {
                cardView.alpha = 1
                cardView.transform = .identity
            }
        )

        // --- Auto-dismiss timer ---
        if let durationMs = durationMs {
            dismissTimer = Timer.scheduledTimer(withTimeInterval: Double(durationMs) / 1000.0, repeats: false) { [weak self] _ in
                self?.eventSink?(["event": "overlay_auto_dismissed"])
                self?.hideOverlay()
            }
        }
    }

    // MARK: - Progress bars

    private func addLinearProgress(to card: UIView, color: UIColor, barHeight: CGFloat, durationSeconds: Double) {
        let bar = UIView()
        bar.backgroundColor = color
        bar.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(bar)

        let widthConstraint = bar.widthAnchor.constraint(equalTo: card.widthAnchor, multiplier: 1.0)
        NSLayoutConstraint.activate([
            bar.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            bar.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            widthConstraint,
            bar.heightAnchor.constraint(equalToConstant: barHeight),
        ])

        self.progressView = bar
        self.progressWidthConstraint = widthConstraint

        // Animate after layout
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self = self, let wc = self.progressWidthConstraint else { return }
            wc.isActive = false
            let shrunk = bar.widthAnchor.constraint(equalToConstant: 0)
            shrunk.isActive = true
            self.progressWidthConstraint = shrunk

            let animator = UIViewPropertyAnimator(duration: durationSeconds, curve: .linear) {
                card.layoutIfNeeded()
            }
            animator.startAnimation()
            self.progressAnimator = animator
        }
    }

    private func addCircularProgress(to card: UIView, color: UIColor, strokeWidth: CGFloat, durationSeconds: Double) {
        card.layoutIfNeeded()
        let size = min(card.bounds.width, card.bounds.height)
        let center = CGPoint(x: card.bounds.midX, y: card.bounds.midY)
        let radius = size / 2.0 - strokeWidth / 2.0

        let trackLayer = CAShapeLayer()
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -.pi / 2, endAngle: 3 * .pi / 2, clockwise: true)
        trackLayer.path = path.cgPath
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = color.withAlphaComponent(0.2).cgColor
        trackLayer.lineWidth = strokeWidth
        trackLayer.lineCap = .round
        card.layer.addSublayer(trackLayer)

        let progressLayer = CAShapeLayer()
        progressLayer.path = path.cgPath
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = color.cgColor
        progressLayer.lineWidth = strokeWidth
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 1.0
        card.layer.addSublayer(progressLayer)
        self.circularProgressLayer = progressLayer

        // Animate strokeEnd from 1 → 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            let anim = CABasicAnimation(keyPath: "strokeEnd")
            anim.fromValue = 1.0
            anim.toValue = 0.0
            anim.duration = durationSeconds
            anim.timingFunction = CAMediaTimingFunction(name: .linear)
            anim.fillMode = .forwards
            anim.isRemovedOnCompletion = false
            progressLayer.add(anim, forKey: "progressAnim")
        }
    }

    // MARK: - Positioning

    private func positionCard(_ card: UIView, in parent: UIView, position: String, xOffset: CGFloat, yOffset: CGFloat) {
        var constraints: [NSLayoutConstraint] = []

        switch position {
        case "center":
            constraints += [
                card.centerXAnchor.constraint(equalTo: parent.centerXAnchor, constant: xOffset),
                card.centerYAnchor.constraint(equalTo: parent.centerYAnchor, constant: yOffset),
            ]
        case "bottom":
            constraints += [
                card.centerXAnchor.constraint(equalTo: parent.centerXAnchor, constant: xOffset),
                card.bottomAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.bottomAnchor, constant: -yOffset),
            ]
        case "topLeft":
            constraints += [
                card.leadingAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.leadingAnchor, constant: xOffset),
                card.topAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.topAnchor, constant: yOffset),
            ]
        case "topRight":
            constraints += [
                card.trailingAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.trailingAnchor, constant: -xOffset),
                card.topAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.topAnchor, constant: yOffset),
            ]
        case "bottomLeft":
            constraints += [
                card.leadingAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.leadingAnchor, constant: xOffset),
                card.bottomAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.bottomAnchor, constant: -yOffset),
            ]
        case "bottomRight":
            constraints += [
                card.trailingAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.trailingAnchor, constant: -xOffset),
                card.bottomAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.bottomAnchor, constant: -yOffset),
            ]
        default: // "top"
            constraints += [
                card.centerXAnchor.constraint(equalTo: parent.centerXAnchor, constant: xOffset),
                card.topAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.topAnchor, constant: yOffset),
            ]
        }

        NSLayoutConstraint.activate(constraints)
    }

    // MARK: - Gesture Handlers

    @objc private func onCardTapped() {
        eventSink?(["event": "overlay_clicked"])
    }

    @objc private func onButtonTapped() {
        eventSink?(["event": "button_clicked"])
        hideOverlay()
    }

    @objc private func onPan(_ gesture: UIPanGestureRecognizer) {
        guard let card = gesture.view, let parent = card.superview else { return }
        let translation = gesture.translation(in: parent)

        switch gesture.state {
        case .began:
            initialCenter = card.center
            showDismissZone(in: parent)

        case .changed:
            card.center = CGPoint(x: initialCenter.x + translation.x, y: initialCenter.y + translation.y)
            let nearBottom = card.center.y > parent.bounds.height - 120
            updateDismissZone(isHovering: nearBottom)

        case .ended, .cancelled:
            let nearBottom = card.center.y > parent.bounds.height - 120
            hideDismissZone()
            if nearBottom {
                eventSink?(["event": "overlay_dismissed"])
                hideOverlay()
            }

        default:
            break
        }
    }

    // MARK: - Dismiss Zone

    private func showDismissZone(in parent: UIView) {
        let zone = UIView()
        zone.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        zone.layer.cornerRadius = 30
        zone.alpha = 0
        zone.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(zone)

        NSLayoutConstraint.activate([
            zone.widthAnchor.constraint(equalToConstant: 60),
            zone.heightAnchor.constraint(equalToConstant: 60),
            zone.centerXAnchor.constraint(equalTo: parent.centerXAnchor),
            zone.bottomAnchor.constraint(equalTo: parent.safeAreaLayoutGuide.bottomAnchor, constant: -20),
        ])

        let icon = UIImageView(image: UIImage(systemName: "xmark"))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        zone.addSubview(icon)
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: zone.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: zone.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 24),
            icon.heightAnchor.constraint(equalToConstant: 24),
        ])

        dismissZoneView = zone
        UIView.animate(withDuration: 0.2) { zone.alpha = 1 }
    }

    private func updateDismissZone(isHovering: Bool) {
        guard let zone = dismissZoneView else { return }
        UIView.animate(withDuration: 0.15) {
            zone.backgroundColor = isHovering
                ? UIColor(red: 1, green: 0.27, blue: 0.27, alpha: 1)
                : UIColor.black.withAlphaComponent(0.6)
            zone.transform = isHovering ? CGAffineTransform(scaleX: 1.2, y: 1.2) : .identity
        }
    }

    private func hideDismissZone() {
        guard let zone = dismissZoneView else { return }
        UIView.animate(withDuration: 0.2, animations: { zone.alpha = 0 }) { _ in
            zone.removeFromSuperview()
            self.dismissZoneView = nil
        }
    }

    // MARK: - Helpers

    private func uiColor(from argb: Int) -> UIColor {
        let alpha = CGFloat((argb >> 24) & 0xFF) / 255.0
        let red   = CGFloat((argb >> 16) & 0xFF) / 255.0
        let green = CGFloat((argb >>  8) & 0xFF) / 255.0
        let blue  = CGFloat( argb        & 0xFF) / 255.0
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

/// A UIViewController that passes touch events through to the Flutter app
/// for any area that doesn't hit a subview.
class PassthroughViewController: UIViewController {
    override func loadView() {
        view = PassthroughView()
    }
}

class PassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}
