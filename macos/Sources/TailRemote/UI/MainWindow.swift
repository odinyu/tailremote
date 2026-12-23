import AppKit

// MARK: - HubViewController

@MainActor
final class HubViewController: NSViewController {
    let model: HubViewModel
    private let onDesiredHeight: ((CGFloat) -> Void)?

    let rootView = ThemedView(
        frame: NSRect(x: 0, y: 0, width: HubTheme.windowWidth, height: HubTheme.initialHeight),
        translatesMask: true,
        style: .windowBackground
    )

    // Titlebar controls
    let titlebarTabsContainer = ThemedView(style: .fill(.labelColor, alpha: 0.06))
    var tailscaleTabBtn: ShareTabButton!
    var directTabBtn: ShareTabButton!
    private let statusPill = ThemedView(pill: true)
    private let statusDot = HubTheme.makeDot(size: 7, color: .systemGreen)
    let statusLabel = HubTheme.makeLabel("", size: 12, weight: .semibold)

    // Scroll & body
    private let scrollView = NSScrollView()
    private let documentView = ThemedView(flipped: true)
    private let bodyStack = HubTheme.makeStack(orientation: .vertical, alignment: .width, spacing: 18)

    // Share section
    private let shareTitleLabel = HubTheme.makeLabel("", size: 12, weight: .semibold, color: .secondaryLabelColor)
    var permissionsBanner: PermissionsBanner!
    let shareCard = HubTheme.makeCard(cornerRadius: 14, hasShadow: true)
    let tailscaleCard = TailscaleShareCard()
    let directCard = DirectShareCard()

    // Headless display section
    private let headlessSectionTitleLabel = HubTheme.makeLabel("", size: 12, weight: .semibold, color: .secondaryLabelColor)
    private let headlessCard = HubTheme.makeCard(cornerRadius: 14, hasShadow: true)
    private let headlessTitleLabel = HubTheme.makeLabel("", size: 14, weight: .semibold)
    private let headlessHintLabel = HubTheme.makeLabel("", size: 12.5, color: .secondaryLabelColor, singleLine: false)
    private let headlessSwitch = NSSwitch()
    private let headlessResolutionTitleLabel = HubTheme.makeLabel("", size: 12.5, color: .secondaryLabelColor)
    private let headlessResolutionPicker = HubActionControl()
    private let headlessResolutionPickerLabel = HubTheme.makeLabel("", size: 12.5, weight: .medium)
    private let headlessResolutionChevron = HubTheme.makeSymbolView("chevron.up.down", size: 10, weight: .semibold, tint: .secondaryLabelColor)

    // Devices section
    private let devicesTitleLabel = HubTheme.makeLabel("", size: 12, weight: .semibold, color: .secondaryLabelColor)
    private let devicesSpinner = NSProgressIndicator()
    let emptyCard = HubTheme.makeCard(cornerRadius: 14, hasShadow: false)
    private let emptyIconView = NSImageView()
    private let emptyTitleLabel = HubTheme.makeLabel("", size: 14, weight: .semibold, singleLine: true)
    private let emptySubtitleLabel = HubTheme.makeLabel("", size: 12.5, color: .secondaryLabelColor, singleLine: false)
    private let emptyAICopyButton = ModernButton(variant: .secondary, compact: true, title: AppLanguage.shared.t("ai.copy"))
    let peersCard = HubTheme.makeCard(cornerRadius: 14, hasShadow: true)
    private let peersStack = HubTheme.makeStack(orientation: .vertical, alignment: .width, spacing: 0)

    // Footer
    private let footerBar = ThemedView(style: .footerBar)
    private let footerVersionBox = NSView()
    private var lastFooterAppVersion: String?
    private let displayErrorLabel = HubTheme.makeLabel("", size: 12, color: .systemRed)
    private let remoteUnlockCheckbox = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let privacyShieldCheckbox = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let autoLockCheckbox = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let launchAtLoginCheckbox = NSButton(checkboxWithTitle: "", target: nil, action: nil)

    private var observers: [NSObjectProtocol] = []
    private var peerRowsByID: [String: PeerRow] = [:]
    private var renderedPeerIDs: [String] = []
    private var renderedState: HubState?

    init(model: HubViewModel, onDesiredHeight: ((CGFloat) -> Void)? = nil) {
        self.model = model
        self.onDesiredHeight = onDesiredHeight
        super.init(nibName: nil, bundle: nil)
    }

    required convenience init?(coder: NSCoder) { fatalError() }

    deinit {
        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    override func loadView() {
        self.view = rootView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildHierarchy()
        bindCallbacks()
        render(model.makeState(), force: true)
    }

    private func buildHierarchy() {
        rootView.onRefreshShortcut = { [weak self] in
            guard let self else { return }
            self.model.refreshPeers()
        }

        // 1. Titlebar (44 pt total: 8 pt top padding + 36 pt bar)
        let titlebarContainer = NSView()
        titlebarContainer.translatesAutoresizingMaskIntoConstraints = false
        let titlebarBar = NSView()
        titlebarBar.translatesAutoresizingMaskIntoConstraints = false
        titlebarContainer.addSubview(titlebarBar)
        rootView.addSubview(titlebarContainer)

        tailscaleTabBtn = ShareTabButton(title: "Tailscale") { [weak self] in self?.model.shareTab = .tailscale }
        directTabBtn = ShareTabButton(title: "LAN / VPN") { [weak self] in self?.model.shareTab = .direct }
        titlebarTabsContainer.layer?.cornerRadius = 8
        titlebarTabsContainer.layer?.cornerCurve = .continuous
        let tabsStack = HubTheme.makeStack([tailscaleTabBtn.control, directTabBtn.control], orientation: .horizontal, alignment: .centerY, spacing: 2)
        titlebarTabsContainer.addSubview(tabsStack)
        tabsStack.pinEdges(to: titlebarTabsContainer, inset: 2)

        // Status pill
        let statusStack = HubTheme.makeStack([statusDot, statusLabel], orientation: .horizontal, alignment: .centerY, spacing: 6)
        statusPill.addSubview(statusStack)
        statusStack.pinEdges(to: statusPill, horizontal: 10, vertical: 5)

        titlebarBar.addSubview(titlebarTabsContainer)
        titlebarBar.addSubview(statusPill)

        NSLayoutConstraint.activate([
            titlebarContainer.topAnchor.constraint(equalTo: rootView.topAnchor),
            titlebarContainer.leadingAnchor.constraint(equalTo: rootView.leadingAnchor),
            titlebarContainer.trailingAnchor.constraint(equalTo: rootView.trailingAnchor),
            titlebarContainer.heightAnchor.constraint(equalToConstant: HubTheme.titlebarHeight),

            titlebarBar.topAnchor.constraint(equalTo: titlebarContainer.topAnchor, constant: 6),
            titlebarBar.leadingAnchor.constraint(equalTo: titlebarContainer.leadingAnchor),
            titlebarBar.trailingAnchor.constraint(equalTo: titlebarContainer.trailingAnchor),
            titlebarBar.heightAnchor.constraint(equalToConstant: 36),

            titlebarTabsContainer.centerXAnchor.constraint(equalTo: titlebarBar.centerXAnchor),
            titlebarTabsContainer.centerYAnchor.constraint(equalTo: titlebarBar.centerYAnchor),

            statusPill.leadingAnchor.constraint(greaterThanOrEqualTo: titlebarTabsContainer.trailingAnchor, constant: 8),
            statusPill.trailingAnchor.constraint(equalTo: titlebarBar.trailingAnchor, constant: -13),
            statusPill.centerYAnchor.constraint(equalTo: titlebarBar.centerYAnchor)
        ])

        // 2. ScrollView & Body
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.scrollerStyle = .overlay
        rootView.addSubview(scrollView)

        scrollView.documentView = documentView
        documentView.addSubview(bodyStack)
        documentView.widthAnchor.constraint(equalTo: scrollView.contentView.widthAnchor).isActive = true
        bodyStack.pinEdges(to: documentView, top: 10, leading: 16, bottom: 18, trailing: 16)

        // Share section
        permissionsBanner = PermissionsBanner { [weak self] kind in self?.model.requestPermission(kind) }
        let shareCardContent = HubTheme.makeStack([tailscaleCard.view, directCard.view], orientation: .vertical, alignment: .width, spacing: 0)
        shareCard.addSubview(shareCardContent)
        shareCardContent.pinEdges(to: shareCard, inset: 16)

        let shareSection = HubTheme.makeStack([shareTitleLabel, permissionsBanner.view, shareCard], orientation: .vertical, alignment: .width, spacing: 9)
        bodyStack.addArrangedSubview(shareSection)

        // Headless display section
        headlessSwitch.controlSize = .small
        headlessSwitch.translatesAutoresizingMaskIntoConstraints = false
        headlessSwitch.target = self
        headlessSwitch.action = #selector(toggleHeadless(_:))
        headlessSwitch.setContentHuggingPriority(.required, for: .horizontal)
        headlessTitleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let headlessHeader = HubTheme.makeStack(
            [headlessTitleLabel, HubTheme.makeSpacer(minWidth: 8), headlessSwitch],
            orientation: .horizontal,
            alignment: .centerY,
            spacing: 10
        )
        headlessHintLabel.preferredMaxLayoutWidth = 420
        headlessHintLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        headlessResolutionPicker.wantsLayer = true
        headlessResolutionPicker.translatesAutoresizingMaskIntoConstraints = false
        headlessResolutionPicker.tracksHover = true
        headlessResolutionPicker.customAccessibilityRole = .popUpButton
        headlessResolutionPicker.layer?.cornerRadius = 8
        headlessResolutionPicker.layer?.cornerCurve = .continuous
        headlessResolutionPicker.layer?.borderWidth = 1
        headlessResolutionPicker.focusRingCornerRadius = 8
        headlessResolutionPickerLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        headlessResolutionChevron.setContentHuggingPriority(.required, for: .horizontal)
        let pickerStack = HubTheme.makeStack(
            [headlessResolutionPickerLabel, headlessResolutionChevron],
            orientation: .horizontal,
            alignment: .centerY,
            spacing: 6
        )
        headlessResolutionPicker.addSubview(pickerStack)
        pickerStack.pinEdges(to: headlessResolutionPicker, horizontal: 10, vertical: 0)
        headlessResolutionPicker.heightAnchor.constraint(equalToConstant: 28).isActive = true
        headlessResolutionPicker.widthAnchor.constraint(greaterThanOrEqualToConstant: 120).isActive = true
        headlessResolutionPicker.onAppearance = { ctrl, dark, hovering in
            guard let layer = ctrl.layer else { return }
            if dark {
                layer.backgroundColor = NSColor.white.withAlphaComponent(hovering ? 0.11 : 0.07).cgColor
                layer.borderColor = NSColor.white.withAlphaComponent(hovering ? 0.22 : 0.14).cgColor
            } else {
                let base = NSColor.controlBackgroundColor
                let bg = hovering ? (base.blended(withFraction: 0.05, of: .labelColor) ?? base) : base
                layer.backgroundColor = bg.cgColor
                layer.borderColor = NSColor.labelColor.withAlphaComponent(hovering ? 0.18 : 0.11).cgColor
            }
        }
        headlessResolutionPicker.onClick = { [weak self] in self?.showResolutionMenu() }

        let resolutionRow = HubTheme.makeStack(
            [headlessResolutionTitleLabel, HubTheme.makeSpacer(minWidth: 8, priority: .init(1)), headlessResolutionPicker],
            orientation: .horizontal,
            alignment: .centerY,
            spacing: 8
        )
        let headlessContent = HubTheme.makeStack(
            [headlessHeader, headlessHintLabel, resolutionRow],
            orientation: .vertical,
            alignment: .width,
            spacing: 10
        )
        headlessCard.addSubview(headlessContent)
        headlessContent.pinEdges(to: headlessCard, inset: 14)

        let headlessSection = HubTheme.makeStack(
            [headlessSectionTitleLabel, headlessCard],
            orientation: .vertical,
            alignment: .width,
            spacing: 9
        )
        bodyStack.addArrangedSubview(headlessSection)

        // Devices section
        devicesSpinner.style = .spinning
        devicesSpinner.controlSize = .mini
        devicesSpinner.translatesAutoresizingMaskIntoConstraints = false
        devicesSpinner.isHidden = true
        devicesTitleLabel.setContentHuggingPriority(.required, for: .horizontal)

        let devicesHeader = HubTheme.makeStack([devicesTitleLabel, devicesSpinner, HubTheme.makeSpacer(priority: .init(1))], orientation: .horizontal, alignment: .centerY, spacing: 6)

        emptyIconView.translatesAutoresizingMaskIntoConstraints = false
        emptyIconView.contentTintColor = .secondaryLabelColor
        emptyIconView.setContentHuggingPriority(.required, for: .horizontal)
        emptyIconView.setContentCompressionResistancePriority(.required, for: .horizontal)
        emptySubtitleLabel.preferredMaxLayoutWidth = 380
        emptyAICopyButton.isHidden = true
        emptyAICopyButton.onClick = { [weak self] in self?.model.copyTroubleshootingForAI(.discovery) }
        let emptyTextStack = HubTheme.makeStack([emptyTitleLabel, emptySubtitleLabel, emptyAICopyButton], orientation: .vertical, alignment: .leading, spacing: 6)
        let emptyRow = HubTheme.makeStack([emptyIconView, emptyTextStack], orientation: .horizontal, alignment: .centerY, spacing: 14)
        emptyCard.addSubview(emptyRow)
        emptyRow.pinEdges(to: emptyCard, inset: 16)

        peersCard.addSubview(peersStack)
        peersStack.pinEdges(to: peersCard)

        let devicesSection = HubTheme.makeStack([devicesHeader, emptyCard, peersCard], orientation: .vertical, alignment: .width, spacing: 9)
        bodyStack.addArrangedSubview(devicesSection)

        // 3. Footer Divider & Footer Bar
        let footerDivider = HubTheme.makeDivider(alpha: 0.5)
        rootView.addSubview(footerDivider)
        rootView.addSubview(footerBar)

        footerVersionBox.translatesAutoresizingMaskIntoConstraints = false
        footerVersionBox.setContentHuggingPriority(.required, for: .horizontal)
        footerVersionBox.setContentCompressionResistancePriority(.required, for: .horizontal)
        footerVersionBox.pinSize(height: 24)

        displayErrorLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        for (cb, action) in [
            (remoteUnlockCheckbox, #selector(toggleRemoteUnlock(_:))),
            (privacyShieldCheckbox, #selector(togglePrivacyShield(_:))),
            (autoLockCheckbox, #selector(toggleAutoLock(_:))),
            (launchAtLoginCheckbox, #selector(toggleLaunchAtLogin(_:)))
        ] {
            cb.target = self
            cb.action = action
            cb.translatesAutoresizingMaskIntoConstraints = false
            cb.setContentHuggingPriority(.required, for: .horizontal)
        }

        let footerStack = HubTheme.makeStack([
            footerVersionBox,
            displayErrorLabel,
            HubTheme.makeSpacer(),
            remoteUnlockCheckbox,
            privacyShieldCheckbox,
            autoLockCheckbox,
            launchAtLoginCheckbox
        ], orientation: .horizontal, alignment: .centerY, spacing: 10)
        footerBar.addSubview(footerStack)
        footerStack.pinEdges(to: footerBar, horizontal: 18, vertical: 12)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: titlebarContainer.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: rootView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: rootView.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerDivider.topAnchor),

            footerDivider.leadingAnchor.constraint(equalTo: rootView.leadingAnchor),
            footerDivider.trailingAnchor.constraint(equalTo: rootView.trailingAnchor),
            footerDivider.bottomAnchor.constraint(equalTo: footerBar.topAnchor),

            footerBar.leadingAnchor.constraint(equalTo: rootView.leadingAnchor),
            footerBar.trailingAnchor.constraint(equalTo: rootView.trailingAnchor),
            footerBar.bottomAnchor.constraint(equalTo: rootView.bottomAnchor)
        ])
    }

    private func bindCallbacks() {
        tailscaleCard.onCopyLink = { [weak self] in self?.model.copyURL() }
        tailscaleCard.onCopyErrorForAI = { [weak self] in self?.model.copyTroubleshootingForAI(.tailscale) }

        directCard.onToggleEnabled = { [weak self] in self?.model.setDirectEnabled($0) }
        directCard.onSelectAddress = { [weak self] in self?.model.selectedDirectAddress = $0 }
        directCard.onCopyLink = { [weak self] in self?.model.copyDirectURL() }
        directCard.onRotateToken = { [weak self] in self?.model.rotateDirectToken() }
        directCard.onCopyErrorForAI = { [weak self] in self?.model.copyTroubleshootingForAI(.direct) }
        directCard.onSetPort = { [weak self] port, done in
            guard let self else { done(nil); return }
            self.model.setDirectPort(port, completion: done)
        }

        model.onChange = { [weak self] state in self?.render(state) }

        let langObs = NotificationCenter.default.addObserver(forName: AppLanguage.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.render(self.model.makeState())
            }
        }
        observers = [langObs]
    }

    func render(_ state: HubState, force: Bool = false) {
        guard force || state != renderedState else { return }
        renderedState = state

        let lang = AppLanguage.shared
        let permissionsReady = state.screenRecording && state.accessibility

        // Titlebar tabs & right controls
        let tsActive = state.remoteURL != nil && state.networkError == nil
        let dnActive = state.directEnabled && state.directError == nil
        tailscaleTabBtn.update(selected: state.shareTab == .tailscale, active: tsActive)
        directTabBtn.update(selected: state.shareTab == .direct, active: dnActive)
        titlebarTabsContainer.isHidden = !permissionsReady

        let online = tsActive || dnActive
        let ready = online && permissionsReady
        statusLabel.stringValue = !online
            ? lang.t("status.offline")
            : (!permissionsReady
                ? lang.t("status.setupNeeded")
                : (state.connections > 0
                    ? lang.t("status.connected", ["count": "\(state.connections)"])
                    : lang.t("status.ready")))
        let statusColor: NSColor = ready ? .systemGreen : .systemOrange
        statusLabel.textColor = ready ? NSColor.labelColor.withAlphaComponent(0.75) : .systemOrange
        statusDot.style = .fill(statusColor)
        statusPill.style = .fill(statusColor, alpha: 0.11)

        // Share section
        shareTitleLabel.stringValue = lang.t("share.title")
        permissionsBanner.view.isHidden = permissionsReady
        shareCard.isHidden = !permissionsReady
        if !permissionsReady {
            directCard.closePortPopover()
            permissionsBanner.update(state: state, lang: lang)
        } else {
            let showTailscale = state.shareTab == .tailscale
            tailscaleCard.view.isHidden = !showTailscale
            directCard.view.isHidden = showTailscale
            if showTailscale {
                directCard.closePortPopover()
                tailscaleCard.update(state: state, lang: lang)
            } else {
                directCard.update(state: state, lang: lang)
            }
        }

        // Headless display section
        headlessSectionTitleLabel.stringValue = lang.t("headless.section")
        headlessTitleLabel.stringValue = lang.t("headless.title")
        headlessSwitch.state = state.headless ? .on : .off
        headlessSwitch.isEnabled = !state.headlessBusy
        let headlessToggleLabel = lang.t("headless.toggle")
        headlessSwitch.toolTip = headlessToggleLabel
        headlessSwitch.setAccessibilityLabel(headlessToggleLabel)
        headlessHintLabel.stringValue = state.headlessBusy
            ? lang.t("headless.working")
            : lang.t(state.headless ? "headless.on" : "headless.help")
        headlessResolutionTitleLabel.stringValue = lang.t("headless.resolution")
        let resolutionLabel = currentResolutionLabel(state)
        headlessResolutionPickerLabel.stringValue = resolutionLabel
        headlessResolutionPicker.customAccessibilityLabel = lang.t("headless.resolution") + ": " + resolutionLabel
        headlessResolutionPicker.toolTip = resolutionLabel
        headlessResolutionPicker.isEnabled = !state.headlessBusy

        // Devices section
        devicesTitleLabel.stringValue = lang.t("devices.title")
        let showSpinner = state.discovering && state.peers.isEmpty
        devicesSpinner.isHidden = !showSpinner
        if showSpinner { devicesSpinner.startAnimation(nil) } else { devicesSpinner.stopAnimation(nil) }

        if let error = state.discoveryError, state.peers.isEmpty {
            emptyCard.isHidden = false
            peersCard.isHidden = true
            clearPeerRowsIfNeeded()
            let showAI = !AITroubleshoot.isSimpleTailscalePrerequisite(error)
            let tunRequired = error == TSAccess.AccessError.tunRequired.errorDescription
            emptyIconView.image = HubTheme.symbolImage("wifi.exclamationmark", size: 22, weight: .regular)
            emptyTitleLabel.stringValue = lang.t("devices.errorTitle")
            emptySubtitleLabel.stringValue = tunRequired
                ? lang.t("tailscale.tunRequired")
                : (showAI ? lang.t("ai.tailscaleFailed") : error)
            emptyAICopyButton.isHidden = !showAI
            if showAI {
                configureAICopyButton(emptyAICopyButton, copied: state.aiCopiedTarget == .discovery, lang: lang)
            }
        } else if state.peers.isEmpty {
            emptyCard.isHidden = false
            peersCard.isHidden = true
            clearPeerRowsIfNeeded()
            emptyIconView.image = HubTheme.symbolImage("laptopcomputer.and.iphone", size: 22, weight: .regular)
            emptyTitleLabel.stringValue = state.discovering ? lang.t("devices.looking") : lang.t("devices.emptyTitle")
            emptySubtitleLabel.stringValue = lang.t("devices.emptySub")
            emptyAICopyButton.isHidden = true
        } else {
            emptyCard.isHidden = true
            peersCard.isHidden = false
            syncPeerRows(state: state, lang: lang)
        }

        // Footer
        updateFooterVersion(state: state)
        displayErrorLabel.stringValue = state.displayError ?? ""
        displayErrorLabel.isHidden = (state.displayError == nil)

        let checkboxAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12.5),
            .foregroundColor: NSColor.secondaryLabelColor
        ]
        remoteUnlockCheckbox.attributedTitle = NSAttributedString(string: lang.t("footer.remoteUnlock"), attributes: checkboxAttrs)
        remoteUnlockCheckbox.state = state.lockScreenAccess ? .on : .off
        remoteUnlockCheckbox.toolTip = lang.t("footer.remoteUnlockHelp")

        privacyShieldCheckbox.attributedTitle = NSAttributedString(string: lang.t("footer.privacy"), attributes: checkboxAttrs)
        privacyShieldCheckbox.state = state.privacyShieldEnabled ? .on : .off
        privacyShieldCheckbox.toolTip = lang.t("footer.privacyHelp")

        autoLockCheckbox.attributedTitle = NSAttributedString(string: lang.t("footer.autoLock"), attributes: checkboxAttrs)
        autoLockCheckbox.state = state.autoLockOnSessionEnd ? .on : .off
        autoLockCheckbox.toolTip = lang.t("footer.autoLockHelp")

        launchAtLoginCheckbox.attributedTitle = NSAttributedString(string: lang.t("footer.launchAtLogin"), attributes: checkboxAttrs)
        launchAtLoginCheckbox.state = state.launchAtLogin ? .on : .off

        notifyDesiredHeight()
    }

    private func makeFooterHoverControl(hoverTint: NSColor, hoverAlpha: CGFloat) -> HubActionControl {
        let btn = HubActionControl()
        btn.wantsLayer = true
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.tracksHover = true
        btn.focusRingCornerRadius = 6
        btn.layer?.cornerRadius = 6
        btn.layer?.cornerCurve = .continuous
        btn.hoverFill = (hoverTint, 0, hoverAlpha)
        return btn
    }

    private func makeFooterIconButton(symbol: String, size: CGFloat, tint: NSColor, tooltip: String, a11y: String, onClick: @escaping () -> Void) -> NSView {
        let btn = makeFooterHoverControl(hoverTint: tint, hoverAlpha: 0.12)
        let icon = HubTheme.makeSymbolView(symbol, size: size, weight: .semibold, tint: tint)
        btn.addSubview(icon)
        btn.pinSize(width: 24, height: 22)
        icon.pinCenter(in: btn)
        btn.toolTip = tooltip
        btn.customAccessibilityLabel = a11y
        btn.onClick = onClick
        return btn
    }

    private func makeFooterSpinnerBox(tooltip: String) -> NSView {
        let box = NSView()
        box.translatesAutoresizingMaskIntoConstraints = false
        let sp = NSProgressIndicator()
        sp.style = .spinning
        sp.controlSize = .small
        sp.translatesAutoresizingMaskIntoConstraints = false
        sp.startAnimation(nil)
        box.addSubview(sp)
        box.toolTip = tooltip
        box.pinSize(width: 22, height: 22)
        sp.pinCenter(in: box)
        return box
    }

    private func updateFooterVersion(state: HubState) {
        guard lastFooterAppVersion != state.appVersion else { return }
        lastFooterAppVersion = state.appVersion
        footerVersionBox.subviews.forEach { $0.removeFromSuperview() }
        let label = HubTheme.makeLabel("v\(state.appVersion)", size: 12, weight: .medium, monospaced: true, color: .secondaryLabelColor)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        footerVersionBox.addSubview(label)
        label.pinEdges(to: footerVersionBox, horizontal: 0, vertical: 0)
    }

    private func removeAllPeerStackSubviews() {
        for view in peersStack.arrangedSubviews {
            peersStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
    }

    private func clearPeerRowsIfNeeded() {
        guard !renderedPeerIDs.isEmpty else { return }
        removeAllPeerStackSubviews()
        peerRowsByID.removeAll()
        renderedPeerIDs.removeAll()
    }

    private func syncPeerRows(state: HubState, lang: AppLanguage) {
        let newIDs = state.peers.map(\.id)

        if newIDs != renderedPeerIDs {
            for id in Array(peerRowsByID.keys) where !newIDs.contains(id) {
                peerRowsByID.removeValue(forKey: id)
            }
            removeAllPeerStackSubviews()

            for (index, peer) in state.peers.enumerated() {
                if index > 0 {
                    peersStack.addArrangedSubview(HubTheme.makeDivider(alpha: 0.45, leadingInset: 62))
                }
                let row: PeerRow
                if let existing = peerRowsByID[peer.id] {
                    row = existing
                } else {
                    let created = PeerRow(
                        peer: peer,
                        incoming: state.incomingPeerIDs.contains(peer.id),
                        isConnecting: state.connectingPeerIDs.contains(peer.id),
                        isWaking: state.wakingPeerIDs.contains(peer.id),
                        wakeFeedback: state.peerWakeFeedback[peer.id],
                        copiedURL: state.copiedPeerID == peer.id,
                        onConnect: { [weak self] targetPeer in self?.model.connect(to: targetPeer) },
                        onWake: { [weak self] targetPeer in self?.model.wake(peer: targetPeer) },
                        onCopyURL: { [weak self] targetPeer in self?.model.copyPeerURL(targetPeer) },
                        onOpenTroubleshooting: { [weak self] in
                            guard let self else { return }
                            NSWorkspace.shared.open(self.troubleshootingURL())
                        }
                    )
                    peerRowsByID[peer.id] = created
                    row = created
                }
                peersStack.addArrangedSubview(row.view)
            }
            renderedPeerIDs = newIDs
        }

        for peer in state.peers {
            peerRowsByID[peer.id]?.update(
                peer: peer,
                incoming: state.incomingPeerIDs.contains(peer.id),
                isConnecting: state.connectingPeerIDs.contains(peer.id),
                isWaking: state.wakingPeerIDs.contains(peer.id),
                wakeFeedback: state.peerWakeFeedback[peer.id],
                copiedURL: state.copiedPeerID == peer.id,
                lang: lang
            )
        }
    }

    func naturalContentHeight() -> CGFloat {
        rootView.layoutSubtreeIfNeeded()
        documentView.layoutSubtreeIfNeeded()
        let scrollContentHeight = documentView.fittingSize.height
        let footerHeight = max(44, footerBar.fittingSize.height + 1)
        return scrollContentHeight + HubTheme.titlebarHeight + footerHeight
    }

    private func notifyDesiredHeight() {
        let desired = naturalContentHeight()
        if desired > 0 {
            onDesiredHeight?(desired)
        }
    }

    private func troubleshootingURL() -> URL {
        let map = [
            "zh-Hans": "/zh", "zh-Hant": "/zh-tw", "ja": "/ja", "ko": "/ko",
            "de": "/de", "fr": "/fr", "es": "/es", "pt": "/pt"
        ]
        let prefix = map[AppLanguage.shared.resolvedCode] ?? ""
        return URL(string: "https://tailremote.com\(prefix)/docs#troubleshooting")!
    }

    private func headlessResolutionKey(_ state: HubState) -> String? {
        if let virtual = state.virtualDisplay {
            return HeadlessPreset.all.first {
                $0.width == virtual.width && $0.height == virtual.height && $0.hiDPI == virtual.hiDPI
            }?.key
        }
        return state.headlessResolution
    }

    private func currentResolutionLabel(_ state: HubState) -> String {
        if let virtual = state.virtualDisplay {
            return "\(virtual.width) × \(virtual.height)"
        }
        return HeadlessPreset.preset(for: state.headlessResolution).label
    }

    private func showResolutionMenu() {
        let state = model.makeState()
        guard !state.headlessBusy else { return }
        let menu = NSMenu()
        let currentKey = headlessResolutionKey(state)
        if let virtual = state.virtualDisplay, currentKey == nil {
            let custom = NSMenuItem(title: "\(virtual.width) × \(virtual.height)", action: nil, keyEquivalent: "")
            custom.state = .on
            custom.isEnabled = false
            menu.addItem(custom)
            menu.addItem(.separator())
        }
        for preset in HeadlessPreset.all {
            let item = NSMenuItem(title: preset.label, action: #selector(headlessResolutionSelected(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = preset.key
            item.state = preset.key == currentKey ? .on : .off
            menu.addItem(item)
        }
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: headlessResolutionPicker.bounds.maxY + 4), in: headlessResolutionPicker)
    }

    @objc private func headlessResolutionSelected(_ sender: NSMenuItem) {
        guard let key = sender.representedObject as? String else { return }
        model.setHeadlessResolution(key)
    }

    @objc private func toggleHeadless(_ sender: NSSwitch) {
        let desired = sender.state == .on
        render(model.makeState(), force: true)
        model.setHeadless(desired)
    }

    @objc private func toggleRemoteUnlock(_ sender: NSButton) {
        let desired = sender.state == .on
        render(model.makeState(), force: true)
        model.setLockScreenAccess(desired)
    }

    @objc private func togglePrivacyShield(_ sender: NSButton) {
        let desired = sender.state == .on
        render(model.makeState(), force: true)
        model.setPrivacyShield(desired)
    }

    @objc private func toggleAutoLock(_ sender: NSButton) {
        let desired = sender.state == .on
        render(model.makeState(), force: true)
        model.setAutoLockOnSessionEnd(desired)
    }

    @objc private func toggleLaunchAtLogin(_ sender: NSButton) {
        let desired = sender.state == .on
        render(model.makeState(), force: true)
        model.setLaunchAtLogin(desired)
    }
}
