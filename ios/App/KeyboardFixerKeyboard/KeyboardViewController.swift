import UIKit

/// KeyboardFixer keyboard extension.
/// اكتب بأي كيبورد، بدّل لكيبورد KeyboardFixer، دوس إصلاح، فالنص اللي قبل
/// المؤشر يتصلح في مكانه. من غير شبكة ومن غير Full Access.
class KeyboardViewController: UIInputViewController {

    private var direction: FixDirection = .auto
    private var directionButton: UIButton!
    private var statusLabel: UILabel!
    private var globeButton: UIButton!
    private var heightConstraint: NSLayoutConstraint?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateGlobeVisibility()
        updateDirectionTitle()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // ~260pt portrait, a bit less in landscape.
        let isLandscape = view.bounds.width > view.bounds.height
        heightConstraint?.constant = isLandscape ? 220 : 260
    }

    // MARK: - UI

    private func makeButton(title: String, fontSize: CGFloat = 19,
                            background: UIColor, titleColor: UIColor = .white) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: fontSize, weight: .bold)
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.7
        button.setTitleColor(titleColor, for: .normal)
        button.backgroundColor = background
        button.layer.cornerRadius = 14
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
        return button
    }

    private func buildUI() {
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1)

        let amber = UIColor(red: 0.95, green: 0.72, blue: 0.02, alpha: 1)
        let card = UIColor(red: 0.13, green: 0.15, blue: 0.21, alpha: 1)
        let card2 = UIColor(red: 0.17, green: 0.20, blue: 0.27, alpha: 1)

        statusLabel = UILabel()
        statusLabel.text = "KeyboardFixer — مصلح الكتابة"
        statusLabel.textColor = UIColor(white: 0.85, alpha: 1)
        statusLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        statusLabel.textAlignment = .center

        directionButton = makeButton(title: "", fontSize: 16, background: card2,
                                     titleColor: amber)
        directionButton.addTarget(self, action: #selector(cycleDirection), for: .touchUpInside)

        let fixSentence = makeButton(title: "✨ إصلاح الجملة", fontSize: 22,
                                     background: amber, titleColor: .black)
        fixSentence.addTarget(self, action: #selector(fixSentenceTapped), for: .touchUpInside)

        let fixWord = makeButton(title: "إصلاح الكلمة", fontSize: 20, background: card)
        fixWord.addTarget(self, action: #selector(fixWordTapped), for: .touchUpInside)

        globeButton = makeButton(title: "🌐", fontSize: 22, background: card2)
        globeButton.addTarget(self, action: #selector(globeTapped), for: .touchUpInside)
        globeButton.widthAnchor.constraint(equalToConstant: 64).isActive = true

        let spaceButton = makeButton(title: "مسافة", fontSize: 17, background: card2)
        spaceButton.addTarget(self, action: #selector(spaceTapped), for: .touchUpInside)

        let returnButton = makeButton(title: "⏎", fontSize: 22, background: card2)
        returnButton.addTarget(self, action: #selector(returnTapped), for: .touchUpInside)
        returnButton.widthAnchor.constraint(equalToConstant: 64).isActive = true

        let deleteButton = makeButton(title: "⌫", fontSize: 24, background: card2)
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        deleteButton.widthAnchor.constraint(equalToConstant: 72).isActive = true

        let topRow = UIStackView(arrangedSubviews: [statusLabel, directionButton])
        topRow.axis = .horizontal
        topRow.spacing = 10
        topRow.alignment = .center
        directionButton.widthAnchor.constraint(equalToConstant: 170).isActive = true

        let fixRow = UIStackView(arrangedSubviews: [fixSentence, fixWord])
        fixRow.axis = .horizontal
        fixRow.spacing = 10
        fixRow.distribution = .fillEqually

        let bottomRow = UIStackView(arrangedSubviews: [globeButton, spaceButton, returnButton, deleteButton])
        bottomRow.axis = .horizontal
        bottomRow.spacing = 10
        bottomRow.alignment = .fill

        let stack = UIStackView(arrangedSubviews: [topRow, fixRow, bottomRow])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        heightConstraint = view.heightAnchor.constraint(equalToConstant: 260)
        heightConstraint?.priority = .defaultHigh

        NSLayoutConstraint.activate([
            heightConstraint!,
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -12),
            fixSentence.heightAnchor.constraint(greaterThanOrEqualToConstant: 64),
            fixWord.heightAnchor.constraint(greaterThanOrEqualToConstant: 64)
        ])
    }

    private func updateGlobeVisibility() {
        // On devices with a system globe key we must not duplicate it.
        globeButton.isHidden = !needsInputModeSwitchKey
    }

    private func updateDirectionTitle() {
        switch direction {
        case .auto:   directionButton.setTitle("الاتجاه: تلقائي ⇄", for: .normal)
        case .enToAr: directionButton.setTitle("English ← عربي", for: .normal)
        case .arToEn: directionButton.setTitle("عربي ← English", for: .normal)
        }
    }

    // MARK: - Actions

    @objc private func cycleDirection() {
        switch direction {
        case .auto: direction = .enToAr
        case .enToAr: direction = .arToEn
        case .arToEn: direction = .auto
        }
        updateDirectionTitle()
    }

    @objc private func globeTapped() {
        advanceToNextInputMode()
    }

    @objc private func spaceTapped() {
        textDocumentProxy.insertText(" ")
    }

    @objc private func returnTapped() {
        textDocumentProxy.insertText("\n")
    }

    @objc private func deleteTapped() {
        textDocumentProxy.deleteBackward()
    }

    @objc private func fixSentenceTapped() {
        fix(segment: sentenceSegment())
    }

    @objc private func fixWordTapped() {
        fix(segment: wordSegment())
    }

    // MARK: - Segment extraction

    /// Text before the cursor since the last sentence boundary / newline.
    private func sentenceSegment() -> String {
        guard let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty else {
            return ""
        }
        let boundaries: Set<Character> = ["\n", ".", "!", "?", "؟", "؛", "…"]
        var start = before.startIndex
        var idx = before.startIndex
        while idx < before.endIndex {
            if boundaries.contains(before[idx]) {
                start = before.index(after: idx)
            }
            idx = before.index(after: idx)
        }
        return String(before[start...])
    }

    /// Last word before the cursor (skipping trailing spaces/punctuation
    /// handling is done by keeping them and re-inserting after conversion).
    private func wordSegment() -> String {
        guard let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty else {
            return ""
        }
        // Walk back over trailing spaces, then over the word itself.
        var end = before.endIndex
        while end > before.startIndex {
            let prev = before.index(before: end)
            if before[prev] == " " || before[prev] == "\n" { end = prev } else { break }
        }
        var start = end
        while start > before.startIndex {
            let prev = before.index(before: start)
            let ch = before[prev]
            if ch.isWhitespace || ch.isPunctuation { break }
            start = prev
        }
        guard start < before.endIndex else { return "" }
        return String(before[start...])
    }

    // MARK: - Fixing

    private func fix(segment: String) {
        let trimmed = segment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            statusLabel.text = "مفيش نص قبل المؤشر يتصلح"
            return
        }
        // Preserve leading/trailing spaces around the converted core.
        let leadingCount = segment.prefix(while: { $0 == " " }).count
        let trailingCount = segment.reversed().prefix(while: { $0 == " " }).count
        let leading = String(repeating: " ", count: leadingCount)
        let trailing = String(repeating: " ", count: trailingCount)

        let converted = KeyboardConverter.convert(trimmed, direction: direction)
        guard converted != trimmed else {
            statusLabel.text = "النص شكله سليم خلاص ✅"
            return
        }

        // Delete the whole segment (grapheme count — لا counts as 2),
        // then insert the fixed text in its place.
        for _ in 0..<segment.count {
            textDocumentProxy.deleteBackward()
        }
        textDocumentProxy.insertText(leading + converted + trailing)
        statusLabel.text = "اتصلح ✅"
    }
}
