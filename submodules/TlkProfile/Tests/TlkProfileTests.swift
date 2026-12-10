import XCTest
import CoreGraphics
import TlkModel
import TlkProfile

/// Fixed-width text: 10 pt per character, lines broken at "\n" and at the width.
private struct StubMeasure: TlkProfileMeasuring {
    let pixel: CGFloat = 1.0 / 3.0

    func lineHeight(_ style: TlkProfileTextStyle) -> CGFloat {
        switch style {
        case .label:
            return 16.0
        case .value, .more:
            return 20.0
        case .additional:
            return 18.0
        }
    }

    func measure(_ text: TlkProfileText, style: TlkProfileTextStyle, width: CGFloat, maxLines: Int) -> TlkProfileTextBox {
        if text.string.isEmpty {
            return .empty
        }
        let perLine = max(1, Int(width / 10.0))
        var lines = 0
        var widest = 0
        for paragraph in text.string.components(separatedBy: "\n") {
            let count = max(1, paragraph.count)
            lines += (count + perLine - 1) / perLine
            widest = max(widest, min(paragraph.count, perLine))
        }
        var truncated = false
        if maxLines > 0 && lines > maxLines {
            lines = maxLines
            truncated = true
        }
        return TlkProfileTextBox(size: CGSize(width: CGFloat(widest) * 10.0, height: CGFloat(lines) * self.lineHeight(style)), lineCount: lines, truncated: truncated)
    }
}

private func texts() -> TlkProfileTexts {
    var texts = TlkProfileTexts()
    texts.phoneMobile = "mobile"
    texts.phoneAnonymous = "anonymous number"
    texts.username = "username"
    texts.link = "link"
    texts.about = "bio"
    texts.botInfo = "info"
    texts.description = "description"
    texts.fakeUser = "fake user"
    texts.fakeBot = "fake bot"
    texts.scamUser = "scam user"
    texts.scamBot = "scam bot"
    texts.fakeChannel = "fake channel"
    texts.fakeGroup = "fake group"
    texts.scamChannel = "scam channel"
    texts.scamGroup = "scam group"
    texts.additionalUsernames = { "also \($0)" }
    return texts
}

/// Records which link set each text asked for; links every "@word".
private final class Detector {
    var asked: [(String, TlkProfileLinkSet)] = []

    func detect(_ text: String, _ set: TlkProfileLinkSet) -> [TlkProfileLink] {
        self.asked.append((text, set))
        if set == .plain {
            return []
        }
        var links: [TlkProfileLink] = []
        let utf16 = Array(text.utf16)
        var i = 0
        while i < utf16.count {
            if utf16[i] == 0x40 {
                var j = i + 1
                while j < utf16.count, utf16[j] != 0x20, utf16[j] != 0x2c {
                    j += 1
                }
                links.append(TlkProfileLink(kind: .mention, location: i, length: j - i, value: String(decoding: utf16[i ..< j], as: UTF16.self)))
                i = j
            } else {
                i += 1
            }
        }
        return links
    }
}

private func peer(_ kind: TlkPeerKind, username: String? = nil, premium: Bool = false) -> TlkPeer {
    return TlkPeer(id: TlkPeerID(rawValue: 7), kind: kind, title: "Ann", username: username, isPremium: premium)
}

private func plan(_ profile: TlkPeerProfile, detector: Detector = Detector()) -> [TlkProfileField] {
    return TlkProfilePlan.fields(profile: profile, texts: texts(), formatPhone: { "+\($0.prefix(3)) \($0.dropFirst(3))" }, detect: detector.detect)
}

final class TlkProfileTests: XCTestCase {
    func testTheSwitchIsOffUnlessAsked() {
        XCTAssertFalse(TlkProfileSwitch.isOn(environment: [:], storedValue: nil))
        XCTAssertTrue(TlkProfileSwitch.isOn(environment: [:], storedValue: true))
        XCTAssertTrue(TlkProfileSwitch.isOn(environment: ["TLK_PROFILE": "1"], storedValue: nil))
        XCTAssertFalse(TlkProfileSwitch.isOn(environment: ["TLK_PROFILE": "0"], storedValue: true))
    }

    func testProfileUsernames() {
        let profile = TlkPeerProfile(peer: peer(.user, username: "ann"), usernames: ["ann_old", "ann", "ann2"])
        XCTAssertEqual(profile.mainUsername, "ann")
        XCTAssertEqual(profile.additionalUsernames, ["ann_old", "ann2"])
        let noMain = TlkPeerProfile(peer: peer(.user), usernames: ["x"])
        XCTAssertEqual(noMain.mainUsername, "x")
        XCTAssertNil(TlkPeerProfile(peer: peer(.user), about: "").visibleAbout)
    }

    func testAUsersRowsInTheOldOrder() {
        let detector = Detector()
        let fields = plan(TlkPeerProfile(peer: peer(.user, username: "ann"), phone: "79001234567", usernames: ["ann", "ann2", "ann3"], about: "hi @bob"), detector: detector)
        XCTAssertEqual(fields.map(\.kind), [.phone, .username, .about])

        let phone = fields[0]
        XCTAssertEqual(phone.label, "mobile")
        XCTAssertEqual(phone.text.string, "+790 01234567")
        XCTAssertEqual(phone.tone, .accent)
        XCTAssertEqual(phone.mode, .singleLine)
        XCTAssertFalse(phone.hasQrButton)

        let username = fields[1]
        XCTAssertEqual(username.text.string, "@ann")
        XCTAssertTrue(username.hasQrButton)
        XCTAssertEqual(username.additional?.string, "also @ann2, @ann3")
        XCTAssertEqual(username.additional?.links.map(\.value), ["@ann2", "@ann3"])

        let about = fields[2]
        XCTAssertEqual(about.label, "bio")
        XCTAssertEqual(about.tone, .primary)
        XCTAssertEqual(about.mode, .multiLine(maxLines: 100))
        XCTAssertEqual(about.text.links.map(\.value), ["@bob"])
        XCTAssertNil(about.collapsedText)
        // Not Premium: Telegram links only.
        XCTAssertTrue(detector.asked.contains(where: { $0.0 == "hi @bob" && $0.1 == .privateBio }))
        XCTAssertTrue(detector.asked.contains(where: { $0.1 == .mentions }))
    }

    func testAPremiumBioGetsAnyWebLink() {
        let detector = Detector()
        _ = plan(TlkPeerProfile(peer: peer(.user, premium: true), about: "x"), detector: detector)
        XCTAssertEqual(detector.asked.first?.1, .publicBio)
    }

    func testAnAnonymousNumberHasItsOwnLabel() {
        let fields = TlkProfilePlan.fields(profile: TlkPeerProfile(peer: peer(.user), phone: "88801234"), texts: texts(), formatPhone: { _ in "+888 0123 4" }, detect: { _, _ in [] })
        XCTAssertEqual(fields.first?.label, "anonymous number")
    }

    func testWarningsReplaceTheAbout() {
        XCTAssertEqual(plan(TlkPeerProfile(peer: peer(.user), about: "real", isFake: true)).last?.text.string, "fake user")
        XCTAssertEqual(plan(TlkPeerProfile(peer: peer(.user), about: "real", isFake: true)).last?.label, "")
        XCTAssertEqual(plan(TlkPeerProfile(peer: peer(.bot), isScam: true)).last?.label, "info")
        XCTAssertEqual(plan(TlkPeerProfile(peer: peer(.bot), isScam: true)).last?.text.string, "scam bot")
        XCTAssertEqual(plan(TlkPeerProfile(peer: peer(.channel), about: "real", isScam: true)).last?.text.string, "scam channel")
        XCTAssertEqual(plan(TlkPeerProfile(peer: peer(.group), isFake: true)).last?.text.string, "fake group")
    }

    func testAChannelsLinkAndDescription() {
        let detector = Detector()
        let fields = plan(TlkPeerProfile(peer: peer(.channel, username: "news"), usernames: ["news", "n2"], about: "about"), detector: detector)
        XCTAssertEqual(fields.map(\.kind), [.channelLink, .about])
        XCTAssertEqual(fields[0].label, "link")
        XCTAssertEqual(fields[0].text.string, "https://t.me/news")
        XCTAssertEqual(fields[0].additional?.string, "also @n2")
        XCTAssertEqual(fields[1].label, "description")
        XCTAssertTrue(detector.asked.contains(where: { $0.0 == "about" && $0.1 == .publicBio }))

        let group = Detector()
        _ = plan(TlkPeerProfile(peer: peer(.group), about: "rules"), detector: group)
        XCTAssertEqual(group.asked.first?.1, .privateBio)
    }

    func testNothingForAPeerWithoutDetails() {
        XCTAssertTrue(plan(TlkPeerProfile(peer: peer(.user))).isEmpty)
        XCTAssertTrue(plan(TlkPeerProfile(peer: peer(.secretChat), phone: "1"))
            .isEmpty)
    }

    func testCollapseTrimsToThreeLines() {
        XCTAssertEqual(TlkProfileCollapse.trimmed("a\nb\nc\nd\ne", lines: 3), "a\nb\nc")
        XCTAssertEqual(TlkProfileCollapse.trimmed("a\nb", lines: 3), "a\nb")
        XCTAssertEqual(TlkProfileCollapse.trimmed("a", lines: 0), "")
        XCTAssertEqual(TlkProfileCollapse.maxLines(fullLineCount: 4, expanded: false, expandedMaxLines: 100), 4)
        XCTAssertEqual(TlkProfileCollapse.maxLines(fullLineCount: 5, expanded: false, expandedMaxLines: 100), 3)
        XCTAssertEqual(TlkProfileCollapse.maxLines(fullLineCount: 5, expanded: true, expandedMaxLines: 100), 100)
        XCTAssertFalse(TlkProfileCollapse.showsMore(expanded: true, truncated: true, trimmed: true))
        XCTAssertTrue(TlkProfileCollapse.showsMore(expanded: false, truncated: false, trimmed: true))

        let field = plan(TlkPeerProfile(peer: peer(.user), about: "1\n2\n3\n4\n5")).first
        XCTAssertEqual(field?.collapsedText?.string, "1\n2\n3")
    }

    func testASingleLineRowsGeometry() {
        let field = TlkProfileField(kind: .phone, label: "mobile", text: TlkProfileText("+7 900"), tone: .accent, mode: .singleLine)
        let layout = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 0.0, safeRight: 0.0, expanded: false, hasTopItem: false, moreText: TlkProfileText("more"), iconSize: .zero, measure: StubMeasure())
        XCTAssertEqual(layout.label, CGRect(x: 16.0, y: 15.0, width: 60.0, height: 16.0))
        XCTAssertEqual(layout.text, CGRect(x: 16.0, y: 34.0, width: 60.0, height: 20.0))
        // 15 + label 16 + 3 + value 20 + 15.
        XCTAssertEqual(layout.height, 69.0)
        XCTAssertNil(layout.more)
        XCTAssertNil(layout.icon)
        XCTAssertNil(layout.additional)
        XCTAssertEqual(layout.highlight, CGRect(x: 0.0, y: 0.0, width: 390.0, height: 69.0))
        XCTAssertEqual(layout.separator, CGRect(x: 16.0, y: 69.0 - 1.0 / 3.0, width: 358.0, height: 1.0 / 3.0))

        let below = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 0.0, safeRight: 0.0, expanded: false, hasTopItem: true, moreText: TlkProfileText("more"), iconSize: .zero, measure: StubMeasure())
        XCTAssertEqual(below.highlight.minY, -1.0 / 3.0)
    }

    func testTheQrButtonAndTheSecondLine() {
        let field = TlkProfileField(kind: .username, label: "username", text: TlkProfileText("@ann"), tone: .accent, mode: .singleLine, additional: TlkProfileText("also @b"), hasQrButton: true)
        let layout = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 10.0, safeRight: 20.0, expanded: false, hasTopItem: false, moreText: TlkProfileText("more"), iconSize: CGSize(width: 24.0, height: 24.0), measure: StubMeasure())
        XCTAssertEqual(layout.text.minX, 26.0)
        // The button is as tall as the row before the second line: 15 + 16 + 3 + 20 + 15 = 69.
        XCTAssertEqual(layout.iconButton, CGRect(x: 390.0 - 20.0 - 69.0, y: 0.0, width: 69.0, height: 69.0))
        XCTAssertEqual(layout.icon, CGRect(x: 390.0 - 36.0 - 24.0 + 5.0, y: 67.0 / 3.0, width: 24.0, height: 24.0))
        XCTAssertEqual(layout.additional, CGRect(x: 26.0, y: 57.0, width: 70.0, height: 18.0))
        XCTAssertEqual(layout.height, 69.0 + 18.0 + 3.0)
    }

    func testALongAboutCollapsesWithMore() {
        let long = String(repeating: "word ", count: 80)
        let field = TlkProfileField(kind: .about, label: "bio", text: TlkProfileText(long), tone: .primary, mode: .multiLine(maxLines: 100))
        let collapsed = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 0.0, safeRight: 0.0, expanded: false, hasTopItem: false, moreText: TlkProfileText("more"), iconSize: .zero, measure: StubMeasure())
        XCTAssertEqual(collapsed.textMaxLines, 3)
        XCTAssertEqual(collapsed.text.height, 60.0)
        XCTAssertEqual(collapsed.more, CGRect(x: 390.0 - 40.0 - 14.0 - 1.0 / 3.0, y: collapsed.text.maxY - 20.0, width: 40.0, height: 20.0))
        XCTAssertEqual(collapsed.moreButton, collapsed.more?.insetBy(dx: -8.0, dy: -8.0))
        XCTAssertEqual(collapsed.moreFade?.width, 90.0)

        let expanded = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 0.0, safeRight: 0.0, expanded: true, hasTopItem: false, moreText: TlkProfileText("more"), iconSize: .zero, measure: StubMeasure())
        XCTAssertEqual(expanded.textMaxLines, 100)
        XCTAssertNil(expanded.more)
        XCTAssertGreaterThan(expanded.height, collapsed.height)
    }

    func testFourLinesShowWhole() {
        let field = TlkProfileField(kind: .about, label: "", text: TlkProfileText("1\n2\n3\n4"), tone: .primary, mode: .multiLine(maxLines: 100))
        let layout = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 0.0, safeRight: 0.0, expanded: false, hasTopItem: false, moreText: TlkProfileText("more"), iconSize: .zero, measure: StubMeasure())
        XCTAssertEqual(layout.textMaxLines, 4)
        XCTAssertNil(layout.more)
        // No label: the value starts at the top inset.
        XCTAssertEqual(layout.text.minY, 15.0)
        XCTAssertEqual(layout.height, 30.0 + 80.0)
    }

    func testTrimmedTextShowsMoreEvenWhenItFits() {
        let field = TlkProfileField(kind: .about, label: "bio", text: TlkProfileText("1\n2\n3\n4\n5"), collapsedText: TlkProfileText("1\n2\n3"), tone: .primary, mode: .multiLine(maxLines: 100))
        let layout = TlkProfileGeometry.layout(field, width: 390.0, safeLeft: 0.0, safeRight: 0.0, expanded: false, hasTopItem: false, moreText: TlkProfileText("more"), iconSize: .zero, measure: StubMeasure())
        XCTAssertEqual(layout.textSource, .collapsed)
        XCTAssertNotNil(layout.more)
    }

    func testLinksAreFoundByOffset() {
        let text = TlkProfileText("hi @bob", links: [TlkProfileLink(kind: .mention, location: 3, length: 4, value: "@bob")])
        XCTAssertNil(text.link(at: 2))
        XCTAssertEqual(text.link(at: 3)?.value, "@bob")
        XCTAssertEqual(text.link(at: 6)?.value, "@bob")
        XCTAssertNil(text.link(at: 7))
    }
}
