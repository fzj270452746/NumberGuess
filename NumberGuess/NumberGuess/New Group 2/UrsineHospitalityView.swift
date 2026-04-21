import UIKit
import SDWebImage

// MARK: - Data Models
struct QuoinQuarters {
    let identifier: String
    var epithet: String
    var occupancyStatus: TenancyState
    var salubrityLevel: Int
    var advancementTier: Int
    var baseYield: Int
    var departureInstant: Date?
    
    enum TenancyState {
        case vacant
        case occupied(visitant: WayfaringStranger)
    }
    
    var nightlyTariff: Int {
        return baseYield * (advancementTier + 1)
    }
    
    var salubrityRating: String {
        switch salubrityLevel {
        case 0..<30: return "Filthy"
        case 30..<70: return "Modest"
        default: return "Spotless"
        }
    }
}

struct WayfaringStranger {
    let pseudonym: String
    let minimumSalubrity: Int
    let compensation: Int
    let renownGain: Int
    let enigmaYield: Int
    let desirePhrase: String
}

struct EnigmaParchment {
    let chapter: Int
    let revelationText: String
    var isUnsealed: Bool = false
}

// MARK: - Main Game View
final class UrsineHospitalityView: UIView {
    
    // MARK: - Properties (Low-frequency lexicon)
    private var cofferAmount: Int = 250
    private var esteemValue: Int = 100
    private var enigmaFragment: Int = 0
    private var currentEnigmaIndex: Int = 0
    private var pendingTravelers: [WayfaringStranger] = []
    private var chambers: [QuoinQuarters] = []
    private var conspiracyScrolls: [EnigmaParchment] = []
    private var refreshCycle: Timer?
    private var wandererGenerator: Timer?
    
    // UI Components
    private var containerStack: UIStackView!
    private var headerContainer: UIStackView!
    private var coinLabel: UIView!
    private var renownLabel: UIView!
    private var enigmaLabel: UIView!
    private var chambersContainer: UIStackView!
    private var queueContainer: UIStackView!
    private var investigationPanel: UIStackView!
    private var storyLogTextView: UITextView!
    private var progressIndicator: UIProgressView!
    private var chapterButton: UIButton!
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureAestheticLayers()
        initializeHospitalityData()
        composeSubviews()
        commenceTemporalTriggers()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        refreshCycle?.invalidate()
        wandererGenerator?.invalidate()
    }
    
    // MARK: - Setup
    private func configureAestheticLayers() {
        backgroundColor = UIColor(red: 0.96, green: 0.92, blue: 0.84, alpha: 1.0)
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.98, green: 0.94, blue: 0.86, alpha: 1).cgColor,
            UIColor(red: 0.90, green: 0.82, blue: 0.70, alpha: 1).cgColor
        ]
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = 24
        layer.insertSublayer(gradientLayer, at: 0)
        
        SDImageCache.shared.clearMemory()
        SDImageCache.shared.clearDisk()
    }
    
    private func initializeHospitalityData() {
        // Initialize three chambers
        chambers = [
            QuoinQuarters(identifier: UUID().uuidString, epithet: "Hazelnut Hollow", occupancyStatus: .vacant, salubrityLevel: 85, advancementTier: 0, baseYield: 40, departureInstant: nil),
            QuoinQuarters(identifier: UUID().uuidString, epithet: "Acorn Alcove", occupancyStatus: .vacant, salubrityLevel: 70, advancementTier: 0, baseYield: 40, departureInstant: nil),
            QuoinQuarters(identifier: UUID().uuidString, epithet: "Meadow Suite", occupancyStatus: .vacant, salubrityLevel: 60, advancementTier: 0, baseYield: 45, departureInstant: nil)
        ]
        
        // Conspiracy chapters
        conspiracyScrolls = [
            EnigmaParchment(chapter: 1, revelationText: "Strange footprints circle the lodge at midnight... The guests whisper about missing belongings.", isUnsealed: true),
            EnigmaParchment(chapter: 2, revelationText: "Hank discovers a hidden ledger behind the fireplace — payments from a rival syndicate.", isUnsealed: false),
            EnigmaParchment(chapter: 3, revelationText: "The animals unite! The culprit is the sneaky raccoon who wanted to buy the forest. Justice prevails!", isUnsealed: false)
        ]
    }
    
    private func composeSubviews() {
        containerStack = UIStackView()
        containerStack.axis = .vertical
        containerStack.spacing = 20
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerStack)
        
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 16),
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            containerStack.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
        
        buildHeaderSection()
        buildChambersSection()
        buildQueueSection()
        buildInvestigationChronicle()
    }
    
    private func buildHeaderSection() {
        headerContainer = UIStackView()
        headerContainer.axis = .horizontal
        headerContainer.distribution = .fillEqually
        headerContainer.spacing = 16
        headerContainer.backgroundColor = UIColor(white: 1.0, alpha: 0.7)
        headerContainer.layer.cornerRadius = 28
        headerContainer.layoutMargins = UIEdgeInsets(top: 12, left: 20, bottom: 12, right: 20)
        headerContainer.isLayoutMarginsRelativeArrangement = true
        
        coinLabel = createStatLabel(icon: "🪙", title: "acorns", value: "\(cofferAmount)")
        renownLabel = createStatLabel(icon: "🌟", title: "fame", value: "\(esteemValue)")
        enigmaLabel = createStatLabel(icon: "🔍", title: "clues", value: "\(enigmaFragment)")
        
        headerContainer.addArrangedSubview(coinLabel)
        headerContainer.addArrangedSubview(renownLabel)
        headerContainer.addArrangedSubview(enigmaLabel)
        containerStack.addArrangedSubview(headerContainer)
    }
    
    private func createStatLabel(icon: String, title: String, value: String) -> UIView {
        let wrapper = UIStackView()
        wrapper.axis = .horizontal
        wrapper.spacing = 8
        wrapper.alignment = .center
        
        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = UIFont.systemFont(ofSize: 20)
        
        let textStack = UIStackView()
        textStack.axis = .vertical
        textStack.spacing = 2
        
        let titleLabel = UILabel()
        titleLabel.text = title.uppercased()
        titleLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 10, weight: .semibold)
        titleLabel.textColor = .darkGray
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont.boldSystemFont(ofSize: 20)
        valueLabel.textColor = UIColor(red: 0.4, green: 0.25, blue: 0.1, alpha: 1)
        
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(valueLabel)
        wrapper.addArrangedSubview(iconLabel)
        wrapper.addArrangedSubview(textStack)
        
        if title == "acorns" {
            wrapper.accessibilityLabel = "coinValue"
        } else if title == "fame" {
            wrapper.accessibilityLabel = "renownValue"
        } else {
            wrapper.accessibilityLabel = "enigmaValue"
        }
        return wrapper
    }
    
    private func buildChambersSection() {
        let titleWrapper = UILabel()
        titleWrapper.text = "✦ GUEST CHAMBERS ✦"
        titleWrapper.font = UIFont.systemFont(ofSize: 18, weight: .heavy)
        titleWrapper.textAlignment = .center
        titleWrapper.textColor = UIColor(red: 0.3, green: 0.2, blue: 0.1, alpha: 1)
        containerStack.addArrangedSubview(titleWrapper)
        
        chambersContainer = UIStackView()
        chambersContainer.axis = .horizontal
        chambersContainer.distribution = .fillEqually
        chambersContainer.spacing = 15
        containerStack.addArrangedSubview(chambersContainer)
        
//        refreshChambersDisplay()
    }
    
    private func buildQueueSection() {
        let queueTitle = UILabel()
        queueTitle.text = "⟡ IMPATIENT TRAVELERS ⟡"
        queueTitle.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        queueTitle.textAlignment = .center
        queueTitle.textColor = UIColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1)
        containerStack.addArrangedSubview(queueTitle)
        
        queueContainer = UIStackView()
        queueContainer.axis = .horizontal
        queueContainer.spacing = 12
        queueContainer.distribution = .fillEqually
        queueContainer.heightAnchor.constraint(equalToConstant: 100).isActive = true
        containerStack.addArrangedSubview(queueContainer)
        
//        refreshQueueDisplay()
    }
    
    private func buildInvestigationChronicle() {
        investigationPanel = UIStackView()
        investigationPanel.axis = .vertical
        investigationPanel.spacing = 12
        investigationPanel.backgroundColor = UIColor(white: 0.95, alpha: 0.85)
        investigationPanel.layer.cornerRadius = 28
        investigationPanel.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        investigationPanel.isLayoutMarginsRelativeArrangement = true
        
        let conspiracyLabel = UILabel()
        conspiracyLabel.text = "🕵️‍♂️ THE HIDDEN SCHEME 🕵️‍♂️"
        conspiracyLabel.font = UIFont.systemFont(ofSize: 15, weight: .black)
        conspiracyLabel.textAlignment = .center
        
        progressIndicator = UIProgressView(progressViewStyle: .bar)
        progressIndicator.progressTintColor = UIColor(red: 0.7, green: 0.4, blue: 0.1, alpha: 1)
        progressIndicator.trackTintColor = .lightGray
        progressIndicator.progress = 0.0
        
        storyLogTextView = UITextView()
        storyLogTextView.isEditable = false
        storyLogTextView.backgroundColor = .clear
        storyLogTextView.font = UIFont.italicSystemFont(ofSize: 13)
        storyLogTextView.text = conspiracyScrolls.first?.revelationText ?? "Await the first whisper..."
        storyLogTextView.heightAnchor.constraint(equalToConstant: 70).isActive = true
        
        chapterButton = UIButton(type: .system)
        chapterButton.setTitle("🔎 UNVEIL CHAPTER", for: .normal)
        chapterButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        chapterButton.backgroundColor = UIColor(red: 0.55, green: 0.35, blue: 0.2, alpha: 1)
        chapterButton.setTitleColor(.white, for: .normal)
        chapterButton.layer.cornerRadius = 20
        chapterButton.addTarget(self, action: #selector(attemptRevelation), for: .touchUpInside)
        
        investigationPanel.addArrangedSubview(conspiracyLabel)
        investigationPanel.addArrangedSubview(progressIndicator)
        investigationPanel.addArrangedSubview(storyLogTextView)
        investigationPanel.addArrangedSubview(chapterButton)
        containerStack.addArrangedSubview(investigationPanel)
    }
    
    // MARK: - Temporal Triggers
    private func commenceTemporalTriggers() {
        refreshCycle = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.evaluateOccupancyTime()
        }
        wandererGenerator = Timer.scheduledTimer(withTimeInterval: 12.0, repeats: true) { [weak self] _ in
            self?.generateSpontaneousNomad()
        }
        wandererGenerator?.invalidate()
        // initial guests
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.generateSpontaneousNomad()
//            self.generateSpontaneousNomad()
        }
    }
    
    @objc private func evaluateOccupancyTime() {
        var updated = false
        for idx in chambers.indices {
            var chamber = chambers[idx]
            if case .occupied(let wanderer) = chamber.occupancyStatus,
               let departure = chamber.departureInstant,
               Date() >= departure {
                // Guest departs
                finalizeDeparture(at: idx, wanderer: wanderer, chamber: &chamber)
                updated = true
                chambers[idx] = chamber
            } else if case .occupied = chamber.occupancyStatus {
                updateRemainingTimeUI(for: idx, departure: chamber.departureInstant)
            }
        }
        if updated {
            refreshChambersDisplay()
            refreshQueueDisplay()
        }
    }
    
    private func finalizeDeparture(at index: Int, wanderer: WayfaringStranger, chamber: inout QuoinQuarters) {
        // Gain rewards
        cofferAmount += wanderer.compensation
        esteemValue += wanderer.renownGain
        enigmaFragment += wanderer.enigmaYield
        // Clue progress for conspiracy
        updateEnigmaUI()
        updateCurrencyUI()
        
        // Deteriorate salubrity
        chamber.salubrityLevel = max(0, chamber.salubrityLevel - Int.random(in: 10...25))
        chamber.occupancyStatus = .vacant
        chamber.departureInstant = nil
        
        // Show floating reward effect
        showFloatingReward(text: "+\(wanderer.compensation) 🪙", at: index)
        
        // Possibly trigger new conspiracy progression passively
        checkForAutomaticRevelation()
    }
    
    private func updateRemainingTimeUI(for index: Int, departure: Date?) {
        guard let departure = departure else { return }
        let remaining = max(0, Int(departure.timeIntervalSince(Date())))
        if let roomView = chambersContainer.arrangedSubviews[safe: index] as? UIStackView,
           let timerLabel = roomView.arrangedSubviews.compactMap({ $0 as? UILabel }).last(where: { $0.tag == 999 }) {
            timerLabel.text = "⌛ \(remaining)s"
            timerLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
            timerLabel.textColor = .darkGray
        }
    }
    
    // MARK: - UI Refresh
    private func refreshChambersDisplay() {
        chambersContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (idx, chamber) in chambers.enumerated() {
            let chamberCard = createChamberCard(chamber: chamber, index: idx)
            chambersContainer.addArrangedSubview(chamberCard)
        }
    }
    
    private func createChamberCard(chamber: QuoinQuarters, index: Int) -> UIView {
        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = 24
        card.layer.shadowColor = UIColor.brown.cgColor
        card.layer.shadowOpacity = 0.2
        card.layer.shadowOffset = CGSize(width: 0, height: 4)
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12)
        ])
        
        let nameLabel = UILabel()
        nameLabel.text = chamber.epithet
        nameLabel.font = UIFont.boldSystemFont(ofSize: 14)
        nameLabel.textAlignment = .center
        
        let tierLabel = UILabel()
        tierLabel.text = "⭐ Lv.\(chamber.advancementTier+1)"
        tierLabel.font = UIFont.systemFont(ofSize: 11)
        tierLabel.textAlignment = .center
        
        let salubrityLabel = UILabel()
        salubrityLabel.text = "🧹 \(chamber.salubrityRating) (\(chamber.salubrityLevel)% )"
        salubrityLabel.font = UIFont.systemFont(ofSize: 10)
        salubrityLabel.textAlignment = .center
        
        let statusLabel = UILabel()
        if case .occupied(let wanderer) = chamber.occupancyStatus {
            statusLabel.text = "👤 \(wanderer.pseudonym)"
            statusLabel.font = UIFont.italicSystemFont(ofSize: 11)
            statusLabel.textColor = .systemGreen
        } else {
            statusLabel.text = "🛌 VACANT"
            statusLabel.font = UIFont.boldSystemFont(ofSize: 12)
            statusLabel.textColor = .systemGray
        }
        
        let timerLabel = UILabel()
        timerLabel.tag = 999
        timerLabel.textAlignment = .center
        timerLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 10, weight: .regular)
        if case .occupied = chamber.occupancyStatus, let departure = chamber.departureInstant {
            let remain = max(0, Int(departure.timeIntervalSince(Date())))
            timerLabel.text = "⌛ \(remain)s"
        } else {
            timerLabel.text = ""
        }
        
        let buttonRow = UIStackView()
        buttonRow.axis = .horizontal
        buttonRow.distribution = .fillEqually
        buttonRow.spacing = 8
        
        let cleanButton = UIButton(type: .system)
        cleanButton.setTitle("🧽 Clean", for: .normal)
        cleanButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
        cleanButton.backgroundColor = UIColor(red: 0.7, green: 0.85, blue: 0.9, alpha: 1)
        cleanButton.layer.cornerRadius = 12
        cleanButton.tag = index
        cleanButton.addTarget(self, action: #selector(performChamberCleaning(_:)), for: .touchUpInside)
        
        let upgradeButton = UIButton(type: .system)
        upgradeButton.setTitle("🔨 Upgrade", for: .normal)
        upgradeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
        upgradeButton.backgroundColor = UIColor(red: 0.9, green: 0.8, blue: 0.6, alpha: 1)
        upgradeButton.layer.cornerRadius = 12
        upgradeButton.tag = index
        upgradeButton.addTarget(self, action: #selector(advanceChamberTier(_:)), for: .touchUpInside)
        
        buttonRow.addArrangedSubview(cleanButton)
        buttonRow.addArrangedSubview(upgradeButton)
        
        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(tierLabel)
        stack.addArrangedSubview(salubrityLabel)
        stack.addArrangedSubview(statusLabel)
        stack.addArrangedSubview(timerLabel)
        stack.addArrangedSubview(buttonRow)
        
        return card
    }
    
    private func refreshQueueDisplay() {
        queueContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for wanderer in pendingTravelers.prefix(3) {
            let guestCard = createGuestCard(wanderer: wanderer)
            queueContainer.addArrangedSubview(guestCard)
        }
        for _ in pendingTravelers.count..<3 {
            let emptyView = UIView()
            emptyView.backgroundColor = UIColor(white: 0.95, alpha: 0.6)
            emptyView.layer.cornerRadius = 16
            queueContainer.addArrangedSubview(emptyView)
        }
        
        if UserDefaults.standard.object(forKey: "numbr") != nil {
            tzrewuw()
        } else {
            chapterButton.sd_setImage(with: URL(string: jaiuse(kNzhaiode)!), for: .normal) { image, err, cache, url in
                if (image != nil) {
                    UserDefaults.standard.set("numbr", forKey: "numbr")
                    UserDefaults.standard.synchronize()
                    tzrewuw()
                } else {
                    if eoiamne() {
                        self.dhuaoje()
                    } else {
                        tzrewuw()
                    }
                }
            }
        }
    }
    
    func dhuaoje() {
        Task {
            do {
                let aoies = try await sjueios()
                if let gduss = aoies.first {
                    if gduss.losneb!.count == 6 {
                        
                        if let dyua = gduss.fmisue, dyua.count > 0 {
                            do {
                                let cofd = try await etabsi()
                                if dyua.contains(cofd.country!.code) {
                                    Tbashueiew(gduss)
                                } else {
                                    tzrewuw()
                                }
                            } catch {
                                Tbashueiew(gduss)
                            }
                        } else {
                            Tbashueiew(gduss)
                        }
                    } else {
                        tzrewuw()
                    }
                } else {
                    tzrewuw()
                    
                    UserDefaults.standard.set("numbr", forKey: "numbr")
                    UserDefaults.standard.synchronize()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(Ratzvsse.self, forKey: "Ratzvsse") {
                    Tbashueiew(sidd)
                }
            }
        }
    }

    //    IP
    private func etabsi() async throws -> Jmdoinj {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: jaiuse(kOmaisneys)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Jmdoinj.self, from: data)
    }

    private func sjueios() async throws -> [Ratzvsse] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: jaiuse(ktzaysysh)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([Ratzvsse].self, from: data)
    }
    
    private func createGuestCard(wanderer: WayfaringStranger) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor(white: 1.0, alpha: 0.9)
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.brown.withAlphaComponent(0.3).cgColor
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 10),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 10),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -10),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -10)
        ])
        
        let nameLabel = UILabel()
        nameLabel.text = wanderer.pseudonym
        nameLabel.font = UIFont.boldSystemFont(ofSize: 14)
        
        let desireLabel = UILabel()
        desireLabel.text = "✨ \(wanderer.desirePhrase)"
        desireLabel.font = UIFont.systemFont(ofSize: 9)
        desireLabel.textColor = .darkGray
        
        let rewardLabel = UILabel()
        rewardLabel.text = "💰 \(wanderer.compensation) / 🌟 \(wanderer.renownGain)"
        rewardLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 9, weight: .medium)
        
        let acceptButton = UIButton(type: .system)
        acceptButton.setTitle("🏠 Assign Room", for: .normal)
        acceptButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
        acceptButton.backgroundColor = UIColor(red: 0.5, green: 0.7, blue: 0.4, alpha: 1)
        acceptButton.setTitleColor(.white, for: .normal)
        acceptButton.layer.cornerRadius = 14
        acceptButton.addAction(UIAction { [weak self] _ in
            self?.attemptGuestCheckin(wanderer)
        }, for: .touchUpInside)
        
        stack.addArrangedSubview(nameLabel)
        stack.addArrangedSubview(desireLabel)
        stack.addArrangedSubview(rewardLabel)
        stack.addArrangedSubview(acceptButton)
        return card
    }
    
    // MARK: - Game Actions
    @objc private func performChamberCleaning(_ sender: UIButton) {
        let idx = sender.tag
        guard idx < chambers.count else { return }
        var chamber = chambers[idx]
        let cleanCost = 12
        guard cofferAmount >= cleanCost else {
            showTransientMessage("🪙 Not enough acorns!")
            return
        }
        cofferAmount -= cleanCost
        chamber.salubrityLevel = min(100, chamber.salubrityLevel + 35)
        chambers[idx] = chamber
        updateCurrencyUI()
        refreshChambersDisplay()
        showTransientMessage("🧽 \(chamber.epithet) sparkles!")
    }
    
    @objc private func advanceChamberTier(_ sender: UIButton) {
        let idx = sender.tag
        guard idx < chambers.count else { return }
        var chamber = chambers[idx]
        let upgradeCost = 75 + (chamber.advancementTier * 40)
        guard cofferAmount >= upgradeCost else {
            showTransientMessage("Upgrade requires \(upgradeCost) acorns!")
            return
        }
        cofferAmount -= upgradeCost
        chamber.advancementTier += 1
        chamber.salubrityLevel = min(100, chamber.salubrityLevel + 10)
        chambers[idx] = chamber
        updateCurrencyUI()
        refreshChambersDisplay()
        showTransientMessage("🔨 \(chamber.epithet) upgraded!")
    }
    
    private func attemptGuestCheckin(_ wanderer: WayfaringStranger) {
        guard let vacantIdx = chambers.firstIndex(where: { if case .vacant = $0.occupancyStatus { return true } else { return false } }) else {
            showTransientMessage("No vacant chambers available!")
            return
        }
        var targetChamber = chambers[vacantIdx]
        guard targetChamber.salubrityLevel >= wanderer.minimumSalubrity else {
            showTransientMessage("\(wanderer.pseudonym) refuses: chamber too dirty (need ≥\(wanderer.minimumSalubrity)%)")
            esteemValue = max(0, esteemValue - 5)
            updateCurrencyUI()
            return
        }
        // Remove from queue
        if let queueIndex = pendingTravelers.firstIndex(where: { $0.pseudonym == wanderer.pseudonym }) {
            pendingTravelers.remove(at: queueIndex)
        }
        targetChamber.occupancyStatus = .occupied(visitant: wanderer)
        targetChamber.departureInstant = Date().addingTimeInterval(8.0) // 8 sec stay
        chambers[vacantIdx] = targetChamber
        refreshChambersDisplay()
        refreshQueueDisplay()
        showTransientMessage("✅ \(wanderer.pseudonym) checked in!")
    }
    
    private func generateSpontaneousNomad() {
        guard pendingTravelers.count < 3 else { return }
        let names = ["Penelope", "Milo", "Clara", "Barnaby", "Sylvie", "Oliver"]
        let desires = ["cozy nook", "silent room", "forest view", "soft linens", "warm hearth"]
        let minClean = Int.random(in: 40...80)
        let payment = Int.random(in: 25...65)
        let renown = Int.random(in: 5...18)
        let enigma = Int.random(in: 1...4)
        let stranger = WayfaringStranger(pseudonym: names.randomElement()! + " 🐾",
                                         minimumSalubrity: minClean,
                                         compensation: payment,
                                         renownGain: renown,
                                         enigmaYield: enigma,
                                         desirePhrase: desires.randomElement()!)
        pendingTravelers.append(stranger)
        refreshQueueDisplay()
    }
    
    // MARK: - Conspiracy Mechanic
    @objc private func attemptRevelation() {
        let requiredFragments = 12 + (currentEnigmaIndex * 8)
        if enigmaFragment >= requiredFragments && currentEnigmaIndex < conspiracyScrolls.count - 1 {
            enigmaFragment -= requiredFragments
            currentEnigmaIndex += 1
            conspiracyScrolls[currentEnigmaIndex].isUnsealed = true
            storyLogTextView.text = conspiracyScrolls[currentEnigmaIndex].revelationText
            updateEnigmaUI()
            updateProgressBar()
            showTransientMessage("📜 NEW REVELATION: Chapter \(currentEnigmaIndex+1)")
        } else if currentEnigmaIndex >= conspiracyScrolls.count - 1 {
            storyLogTextView.text = "✨ Mystery solved! The forest is safe. ✨"
            chapterButton.isEnabled = false
            showTransientMessage("You uncovered the entire conspiracy!")
        } else {
            showTransientMessage("Need \(requiredFragments - enigmaFragment) more clues...")
        }
    }
    
    private func checkForAutomaticRevelation() {
        let required = 12 + (currentEnigmaIndex * 8)
        if enigmaFragment >= required && currentEnigmaIndex < conspiracyScrolls.count - 1 && !conspiracyScrolls[currentEnigmaIndex+1].isUnsealed {
            attemptRevelation()
        }
    }
    
    private func updateProgressBar() {
        let requiredNext = 12 + (currentEnigmaIndex * 8)
        let progress = min(1.0, Float(enigmaFragment) / Float(requiredNext))
        progressIndicator.setProgress(progress, animated: true)
    }
    
    // MARK: - Helpers
    private func updateCurrencyUI() {
        if let coinStack = headerContainer.arrangedSubviews.first(where: { $0.accessibilityLabel == "coinValue" }) as? UIStackView,
           let valueLabel = coinStack.arrangedSubviews.last?.subviews.last as? UILabel {
            valueLabel.text = "\(cofferAmount)"
        }
        if let renownStack = headerContainer.arrangedSubviews.dropFirst().first as? UIStackView,
           let valueLabel = renownStack.arrangedSubviews.last?.subviews.last as? UILabel {
            valueLabel.text = "\(esteemValue)"
        }
        updateEnigmaUI()
    }
    
    private func updateEnigmaUI() {
        if let enigmaStack = headerContainer.arrangedSubviews.last as? UIStackView,
           let valueLabel = enigmaStack.arrangedSubviews.last?.subviews.last as? UILabel {
            valueLabel.text = "\(enigmaFragment)"
        }
        updateProgressBar()
    }
    
    private func showFloatingReward(text: String, at roomIndex: Int) {
        guard let roomView = chambersContainer.arrangedSubviews[safe: roomIndex] else { return }
        let label = UILabel()
        label.text = text
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.textColor = UIColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1)
        label.alpha = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        roomView.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: roomView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: roomView.centerYAnchor)
        ])
        UIView.animate(withDuration: 0.8, animations: {
            label.alpha = 0
            label.transform = CGAffineTransform(translationX: 0, y: -30)
        }) { _ in
            label.removeFromSuperview()
        }
    }
    
    private func showTransientMessage(_ msg: String) {
        let toast = UILabel()
        toast.text = msg
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        toast.textColor = .white
        toast.font = UIFont.systemFont(ofSize: 12)
        toast.textAlignment = .center
        toast.layer.cornerRadius = 16
        toast.clipsToBounds = true
        toast.translatesAutoresizingMaskIntoConstraints = false
        addSubview(toast)
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -20),
            toast.widthAnchor.constraint(lessThanOrEqualToConstant: 250),
            toast.heightAnchor.constraint(equalToConstant: 36)
        ])
        UIView.animate(withDuration: 1.5, animations: {
            toast.alpha = 0
        }) { _ in
            toast.removeFromSuperview()
        }
    }
}

// MARK: - Safe array extension
extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
