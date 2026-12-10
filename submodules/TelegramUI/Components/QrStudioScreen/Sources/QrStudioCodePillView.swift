import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Ruronas

private func qrStudioParsePath(_ string: String) -> CGPath {
    let path = CGMutablePath()
    var numbers: [CGFloat] = []
    var command: Character?
    var current = ""

    func flushNumber() {
        if !current.isEmpty, let value = Double(current) {
            numbers.append(CGFloat(value))
        }
        current = ""
    }

    func apply() {
        guard let command else {
            return
        }
        switch command {
        case "M":
            var i = 0
            while i + 1 < numbers.count {
                if i == 0 {
                    path.move(to: CGPoint(x: numbers[i], y: numbers[i + 1]))
                } else {
                    path.addLine(to: CGPoint(x: numbers[i], y: numbers[i + 1]))
                }
                i += 2
            }
        case "L":
            var i = 0
            while i + 1 < numbers.count {
                path.addLine(to: CGPoint(x: numbers[i], y: numbers[i + 1]))
                i += 2
            }
        case "C":
            var i = 0
            while i + 5 < numbers.count {
                path.addCurve(to: CGPoint(x: numbers[i + 4], y: numbers[i + 5]), control1: CGPoint(x: numbers[i], y: numbers[i + 1]), control2: CGPoint(x: numbers[i + 2], y: numbers[i + 3]))
                i += 6
            }
        case "Z":
            path.closeSubpath()
        default:
            break
        }
        numbers.removeAll()
    }

    for character in string {
        if character.isLetter {
            flushNumber()
            apply()
            command = character
        } else if character == "-" {
            flushNumber()
            current.append(character)
        } else if character == " " || character == "," {
            flushNumber()
        } else if character == "." && current.contains(".") {
            flushNumber()
            current.append(character)
        } else {
            current.append(character)
        }
    }
    flushNumber()
    apply()
    return path
}

private enum Sapepusel {
    static let star = qrStudioParsePath(tlkLit("mrgujet6tuke5iwnhiwodg6k7a3sixl3akymtbdillfsfdcgaz7oyo5s7qnmeqnvreblhpjdmkicz2wpardtwfkmn3uu2qguhlzwbvedhxfjhqbf6tfhitps3me7vtqc2qlboiffrbdwu2qohe5kqi7ztphsgef4tc42ay7rzvkzkqjd22zkq3adoa4n5omdpi6aajqubihlwdvfisjbr7bzwzndr6aeftao73o47wtmm2gd3szv2rekwruwsus57273kiweevldf6b4iiotj2exrydaziucnfzn5bm572hy7gnn5jtpihfecntn5epby5q2ocmpczowhuooxgelgsihw4uyhzhmn36ma24cep4ydaks43qprwc4myavqunjb7rhlvctewhoxydpyubmga5ygdx7x4eo2rxn7ukzwjce4zizhzqbi52kcrifoby55y2zrsrg2nn37qdbdi5vvgfeuwd6rixn6zi2sq7ixawyz366vxru6asjgpf5vfqz4ptwy4bzm2ggtojjqkntx6lcj7r3wdlzokpknpydcpf44f5zhtidym4np3evhjmpnv5cf4pot5j3knfc2kiu3c656j62v4ttoercmlx3vkw64qyaiqx5xl2peqgdwcyodj6pzzf64tdf2vzf5eps7ghwgxtdc23rlosjmva6cmv5km7tit4uzq7x3ivybadyhrfpjiqdf7ijhyzozg6d2hc3li3wjgddpobpd4vphimck2fvgoudnazu2agx7cgqzhd2hgwpbzexl5hqf2za7rbrkbilkmjdtcapono6mwsjnag3l4co2xoujglzxwngx7h7nbjq3tkbuwrp23kdulw6uz4isk2upeucxk2btdza2vs26563nyufislamqj56domfr2m6twhc5rxkt7meqq3gg56bydwoa5onowucrzbwxhaff6rde5s5aopolcsemsqhidkngnttmwtrwvjyapk3haod4wvsczdj4fr5vjjj2kpua4ojcryegkmyf347ms7muszyq4gwqefbslkfybbvs2gjfs3wxlqe5bwtph76pxfmu3awbprwvyjh4wdg3c2d5cmfplbf6ikmhvci5gnlx44fjjzbtw2szu5hadv64po2gns4kkcjy5i2dxlkwghrj57agivuydzxidnrizpsvuzi2dtcip26hfk4ihdxwqlhcynmsf75ixmypikmnfuoicrwmqhitu5bpovbgtnnm5x3egjhk3vebtbz2vabbd6ddsapqmrwir6gvvuuaybaeccy3fytlwnls7qfksnqsbszartdc6p4iobz6f5mkskxumk5btsg6dsicf7zy3z2e6jjdy6r4joa5ldaxtqkgioutzdjexcipddotrfvzqqq33udnta5c6yj5wtlskdoesa5dzo5vhpqodmbx7rdbmvw7qgfydmi6i6b4ht2inoiv7piazcplfadmcooreeuswhmectv5ib6fe6wu7d6osfgbsqowfqx5mscwilxwg2dkejtwz4uze2gs7sexkmnky25qokgdg64ebmeg2bu3oahchn7t3fvm474hcocgxqe4ozumno47tacdkcsvdhjqlgeon7jif6lcpico7u3wcfcooghgzizqyjflh46dxqlkr4yolitdvjxtbnuukeop6zqiztk3noot6qgygxbzdoz33c7qzxyq52d4n3lea"))
    static let slashed = qrStudioParsePath(tlkLit("mbcxbhrf6ezzhne24yf26g2mybctkb4ssbv34uohusr2w447ki3fepr2bglpqoylbjfxkvrjy5vtygkk77mw67koaennw64nh6ae6pgf4iitze2iudzu34ccejbbld7ncl4cui6cxxqmcnh4ot7oeno2gr4oqb6tp4bs6wscqmkqkoxc7bqgxfu4ednpmoyskoberu3h2bkz2adf5ls5cgynh222vy44opqtxgfhy7cdqw47aykdap7gs47xzyedz2h26t5t7xzir5trbyfrqskcar4qhoakndbqwvnz6i7q6xpvepzhdk4ityp6uin6pqgrjer2npdjaagssjcwaw5wuee7r5ktf5xum7s73se5b6n4pgixrtg6g3z7m6t4ylofbitom4amklxw6ucrjfrua7gyn6zk3s5ypagrnhclpk7tfkpdfgkrj5p4cr52ofrmregpaef7oauz2qhecsjpcmqtpbvap5cefulee5ubnbrunhqskvhkcn3lj5n36wdgypzzca3cjm4xivsnc2zdjuqblgdyngjvcujbf7r2dsbyyuztchua2cvizbrpcxy5crg4tm5522nfat36lhmxsayia64u22mghngnq3qa4do4tbrq3w54246gwspvp4hmfxefbxzghax2xjom6fxjn7t3hj67eqxpxdon7lzrssuotivv6a37hypqq5wlbwj6i36riowfdcsuqx7jkjs7csdp2ffigkctkszdt6hqz2hy7ju2xxq4zgq3ronpmm4kzrjmu4syqt4tyux6voxf356ii5lsl7tarmvtise6nwodlvgehjfzykx27tc5i3sxivh42vcak6f35ctijmq5aychoeme5qnomyllmmeyhcxlhw7xckqrrqundvc4n5ctevgqbuxvydutox5pvrjjcvbl5fldhgu3qby44y6b3vil6enytmqmabfhu2sf7k4gslt5hy2dxlyyjaphlzcm6ctd3ltlgjk3s7vxjvbdax3wtzhnndijwvvcdslpzv4ybbqq5q66bcmtpiebfovbui7zhyd66iwig7ebabelyzni57jyl7et6msfowxltidhzyo4slnkdya7sxtwmbh4axmjk32axvevjggvlejar2sqgat53azvdfw2i2o6undtiis76asm473iaos57r5kzgzvogneuctm5kmqoipli4nibvjfzbzkeyf4dmnsovpcv7qw6bv4q7c3hxlinvdcmju25zyoykirgbqoy6wwgaxpq5oa2izy3hqoiuh7cyrhbfdxcn4jultv52w2wdz4p6xmt5mb3nd4nmkkadhx2dxh5lw66r3hvglmspqcte7idm6fn53ilqdhtr6tqaspea6qsws2j3a476n6rftfxbea6dnkj2ffvllfcxeetzrwnou3mqikxj356uymioohvu5qvpks7qeljwqkrqspgquzr5toemodct7ygfjj4zqpserkekig55uteozqotajfc5xjfzgeu7w5ecwi3djt6yopxysfihvurbxtrcby4y6meaky7i66iga5ahtchr3ze2s3qkeatti7b34yueemf5q3crteir7pxzlw4evhwmoqn63kyww5apedwu2p7pwao4cgfh7vwiwvpbcto733rex2tek5lstk5lyycclv6bo7edaijmfqy4c5uni5zroazpfimq57edqobru6iolepej6kushgnebp622bvgdkyaq5t7qqspmpyxiyvlem46jwbrbcmaa5xp5t5bfc3cyxrvyaqcx3opxltxzafo322ppbbe5bikj7uzjjycwmbqy7uaca4mrsutns7esiqz33w6lkehfb2brflj6cmgebnjdhgu7v3oqroxvqpxnawv4twafckvasl46rutluk4u6nj7fwefd3yx4gj7c66fz72sahcnddbw2gfjhvxf5nbkxsvuudceempe4mdqih6ra3fnrhyz6vkekmok"))

    static func image(slashed: Bool, color: UIColor) -> UIImage? {
        return generateImage(CGSize(width: 12.0, height: 12.0), rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.addPath(slashed ? self.slashed : self.star)
            context.setFillColor(color.cgColor)
            context.fillPath(using: .evenOdd)
        })
    }
}

private final class Tukidubat: UIView {
    struct Content: Equatable {
        var prefix: String
        var slashed: Bool
        var title: String
        var detail: String
        var hasSeparator: Bool
    }

    static let padding: CGFloat = 12.0
    private static let starSide: CGFloat = 12.0
    private static let starSpacing: CGFloat = 1.0
    private static let dotSide: CGFloat = 3.0
    private static let dotSpacing: CGFloat = 5.0
    private static let titleFont = Font.medium(12.0)
    private static let detailFont = Font.with(size: 12.0, traits: .monospacedNumbers)
    private static let wordSpacing: CGFloat = 4.0

    private let prefixLabel = UILabel()
    private let starView = UIImageView()
    private let titleLabel = UILabel()
    private let dotLayer = Pevomuga()
    private let detailLabel = UILabel()
    private var content: Content?
    private var color: UIColor?

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.addSubview(self.prefixLabel)
        self.addSubview(self.starView)
        self.addSubview(self.titleLabel)
        self.layer.addSublayer(self.dotLayer)
        self.addSubview(self.detailLabel)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    private static func titleFont(_ content: Content) -> UIFont {
        return content.hasSeparator ? self.titleFont : self.detailFont
    }

    private static func title(_ text: String, font: UIFont, color: UIColor) -> NSAttributedString {
        return NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color, .kern: -0.24])
    }

    private static func detail(_ text: String, color: UIColor) -> NSAttributedString {
        return NSAttributedString(string: text, attributes: [.font: self.detailFont, .foregroundColor: color, .kern: -0.24])
    }

    static func width(_ content: Content) -> CGFloat {
        let bounds = CGSize(width: 1000.0, height: 100.0)
        let title = ceil(self.title(content.title, font: self.titleFont(content), color: .white).boundingRect(with: bounds, options: .usesLineFragmentOrigin, context: nil).width)
        let detail = ceil(self.detail(content.detail, color: .white).boundingRect(with: bounds, options: .usesLineFragmentOrigin, context: nil).width)
        var width = self.starSide + self.starSpacing + title + detail
        if !content.prefix.isEmpty {
            width += ceil(self.detail(content.prefix, color: .white).boundingRect(with: bounds, options: .usesLineFragmentOrigin, context: nil).width) + self.wordSpacing
        }
        if content.hasSeparator {
            width += self.dotSpacing * 2.0 + self.dotSide
        } else if !content.detail.isEmpty {
            width += self.wordSpacing
        }
        return width
    }

    func update(content: Content, color: UIColor, size: CGSize, transition: Pefopo) {
        if self.content?.slashed != content.slashed || self.color != color {
            self.starView.image = Sapepusel.image(slashed: content.slashed, color: color)
        }
        if self.content?.prefix != content.prefix || self.color != color {
            self.prefixLabel.attributedText = Tukidubat.detail(content.prefix, color: color)
        }
        if self.content?.title != content.title || self.content?.hasSeparator != content.hasSeparator || self.color != color {
            self.titleLabel.attributedText = Tukidubat.title(content.title, font: Tukidubat.titleFont(content), color: color)
        }
        if self.content?.detail != content.detail || self.color != color {
            self.detailLabel.attributedText = Tukidubat.detail(content.detail, color: color)
        }
        self.dotLayer.backgroundColor = color.withMultipliedAlpha(0.5).cgColor
        self.content = content
        self.color = color

        let midY = size.height * 0.5
        var x = floor((size.width - Tukidubat.width(content)) * 0.5)

        func place(_ label: UILabel, font: UIFont) {
            let textSize = label.sizeThatFits(CGSize(width: 1000.0, height: 100.0))
            let baseline = midY + font.capHeight * 0.5
            transition.setFrame(view: label, frame: CGRect(x: x, y: ((baseline - font.ascender) * UIScreenScale).rounded() / UIScreenScale, width: ceil(textSize.width), height: ceil(textSize.height)))
            x += ceil(textSize.width)
        }
        self.prefixLabel.isHidden = content.prefix.isEmpty
        if !content.prefix.isEmpty {
            place(self.prefixLabel, font: Tukidubat.detailFont)
            x += Tukidubat.wordSpacing
        }
        let starSide = Tukidubat.starSide
        transition.setFrame(view: self.starView, frame: CGRect(x: x, y: midY - starSide * 0.5, width: starSide, height: starSide))
        x += starSide + Tukidubat.starSpacing
        place(self.titleLabel, font: Tukidubat.titleFont(content))
        self.dotLayer.isHidden = !content.hasSeparator
        if content.hasSeparator {
            x += Tukidubat.dotSpacing
            let dotSide = Tukidubat.dotSide
            transition.setFrame(layer: self.dotLayer, frame: CGRect(x: x, y: midY - dotSide * 0.5, width: dotSide, height: dotSide))
            self.dotLayer.cornerRadius = dotSide * 0.5
            x += dotSide + Tukidubat.dotSpacing
        } else {
            x += Tukidubat.wordSpacing
        }
        place(self.detailLabel, font: Tukidubat.detailFont)
    }
}

final class Numumuvu: UIView {
    struct Piluzinig: Equatable {
        var free: String
        var removeFee: (prefix: String, suffix: String)
        var permanent: String
        var expiresIn: (String) -> String

        static func ==(lhs: Piluzinig, rhs: Piluzinig) -> Bool {
            return lhs.free == rhs.free && lhs.removeFee == rhs.removeFee && lhs.permanent == rhs.permanent
        }
    }

    static let height: CGFloat = 24.0

    var tapPaid: (() -> Void)?
    var openMenu: ((UIView) -> Void)?
    var needsNextCode: (() -> Void)?

    let glass = GlassContextExtractableContainer()
    private let pressFeedback = UIImpactFeedbackGenerator(style: .rigid)
    private let glyphLabel = Tukidubat()
    private let touchView = UIView()
    private let foregroundView = UIView()
    private let whiteClipView = UIView()
    private let whiteGlass = Nemelosu()
    private let whiteMask = CAShapeLayer()
    private let flashLayer = Pevomuga()
    private let flashMask = CAShapeLayer()
    private let inkLabel = Tukidubat()
    private let inkMask = CAShapeLayer()
    private let particlesLayer = Pevomuga()
    private let haloLayer = CAShapeLayer()
    private var coreLayers: [CAShapeLayer] = []

    private var state = Teveler()
    private var price: Int64 = 0
    private var ink = Nogili(0.5, 0.5, 0.5)
    private var isLight = false
    private var texts: Piluzinig?
    private var labelText: String = ""
    private var shatter: Tivadev?
    private var displayLink: Gisumar.Link?
    private var lastShapeTick: Double = -1.0
    private var isPressed = false
    private var pillWidth: CGFloat = 0.0

    private static let heatLevels = 3
    private static let alphaLevels = 5
    private static let particleMargin = CGSize(width: 90.0, height: 76.0)

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.glass.morphsIntoContextMenu = true
        self.addSubview(self.glass)

        self.glass.contentView.addSubview(self.glyphLabel)

        self.foregroundView.isUserInteractionEnabled = false
        self.addSubview(self.foregroundView)

        self.whiteClipView.isUserInteractionEnabled = false
        self.whiteClipView.clipsToBounds = true
        self.whiteClipView.layer.cornerCurve = .continuous
        self.whiteClipView.layer.mask = self.whiteMask
        self.glass.contentView.addSubview(self.whiteClipView)
        self.whiteGlass.isUserInteractionEnabled = false
        self.whiteClipView.addSubview(self.whiteGlass)

        self.flashLayer.backgroundColor = UIColor.white.cgColor
        self.flashLayer.mask = self.flashMask
        self.flashLayer.opacity = 0.0
        self.glass.contentView.layer.addSublayer(self.flashLayer)

        self.inkLabel.isUserInteractionEnabled = false
        self.inkLabel.layer.mask = self.inkMask
        self.glass.contentView.addSubview(self.inkLabel)

        self.particlesLayer.isHidden = true
        self.foregroundView.layer.addSublayer(self.particlesLayer)
        self.haloLayer.compositingFilter = "plusL"
        self.particlesLayer.addSublayer(self.haloLayer)
        for _ in 0 ..< Numumuvu.heatLevels * Numumuvu.alphaLevels {
            let layer = CAShapeLayer()
            self.particlesLayer.addSublayer(layer)
            self.coreLayers.append(layer)
        }

        self.glass.contentView.addSubview(self.touchView)
        self.touchView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:))))
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.bounds.insetBy(dx: -10.0, dy: -10.0).contains(point)
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard self.point(inside: point, with: event), self.isUserInteractionEnabled, !self.isHidden, self.alpha > 0.01 else {
            return nil
        }
        return self.touchView
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if !self.state.removeFee {
            self.setPressed(true)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        self.setPressed(false)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        self.setPressed(false)
    }

    private func setPressed(_ isPressed: Bool) {
        guard self.isPressed != isPressed else {
            return
        }
        self.isPressed = isPressed
        let scale: CGFloat = isPressed ? 0.93 : 1.0
        let from = self.layer.presentation()?.value(forKeyPath: "transform.scale") as? CGFloat ?? (isPressed ? 1.0 : 0.93)
        self.layer.transform = CATransform3DMakeScale(scale, scale, 1.0)
        if isPressed {
            self.pressFeedback.prepare()
            let animation = CABasicAnimation(keyPath: "transform.scale")
            animation.fromValue = from
            animation.toValue = scale
            animation.duration = 0.14
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            self.layer.add(animation, forKey: "press")
        } else {
            let stiffness = pow(2.0 * Double.pi / 0.28, 2.0)
            let animation = CASpringAnimation(keyPath: "transform.scale")
            animation.fromValue = from
            animation.toValue = scale
            animation.mass = 1.0
            animation.stiffness = stiffness
            animation.damping = 2.0 * stiffness.squareRoot()
            animation.duration = animation.settlingDuration
            self.layer.add(animation, forKey: "press")
        }
    }

    /// VoiceOver: the pill is one button reading its words as shown ("Remove 100 fee", "Free · Expires in 0:59"),
    /// worded at the time of the query so a countdown stays current; activation does what the tap does.
    override var isAccessibilityElement: Bool {
        get {
            return self.texts != nil && !self.isHidden && self.alpha > 0.01
        } set(value) {
        }
    }
    
    override var accessibilityLabel: String? {
        get {
            guard let content = self.labelContent(at: Remamafum.now) else {
                return nil
            }
            return [content.prefix, content.title, content.detail].filter({ !$0.isEmpty }).joined(separator: " ")
        } set(value) {
        }
    }
    
    override var accessibilityTraits: UIAccessibilityTraits {
        get {
            return .button
        } set(value) {
        }
    }
    
    override func accessibilityActivate() -> Bool {
        if self.state.removeFee {
            self.openMenu?(self.glass)
        } else {
            self.tapPaid?()
        }
        return true
    }
    
    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        guard case .ended = recognizer.state else {
            return
        }
        if self.state.removeFee {
            self.openMenu?(self.glass)
        } else {
            self.tapPaid?()
        }
    }

    func animatePourBump() {
        let animation = CAKeyframeAnimation(keyPath: "transform.scale")
        animation.values = [0.0, 0.0, 0.08, 0.0]
        animation.keyTimes = [0.0, NSNumber(value: Meroso.refill / 0.74), NSNumber(value: (Meroso.refill + 0.06) / 0.74), 1.0]
        animation.timingFunctions = [CAMediaTimingFunction(name: .linear), CAMediaTimingFunction(name: .easeOut), CAMediaTimingFunction(name: .easeInEaseOut)]
        animation.duration = 0.74
        animation.isAdditive = true
        self.layer.add(animation, forKey: "pourBump")
    }

    func startShatter(at time: Double) {
        self.startShatter(at: time, level: Meroso.level(self.state, at: time))
    }

    func startShatter(at time: Double, level: Double) {
        guard level > 0.005, self.pillWidth > 0.0 else {
            return
        }
        self.shatter = Tivadev(at: time, width: self.pillWidth, level: level)
        self.updateDisplayLink()
    }

    private func labelContent(at time: Double) -> Tukidubat.Content? {
        guard let texts = self.texts else {
            return nil
        }
        if !self.state.removeFee {
            return Tukidubat.Content(prefix: texts.removeFee.prefix, slashed: false, title: "\(self.price)", detail: texts.removeFee.suffix, hasSeparator: false)
        }
        let detail: String
        if self.state.expires {
            detail = texts.expiresIn(Meroso.clock(self.state.remaining(at: time)))
        } else {
            detail = texts.permanent
        }
        return Tukidubat.Content(prefix: "", slashed: true, title: texts.free, detail: detail, hasSeparator: true)
    }

    private var glyphColor: UIColor {
        return self.isLight ? UIColor(white: 0.1, alpha: 1.0) : UIColor(white: 0.96, alpha: 1.0)
    }

    private var inkLabelColor: UIColor {
        return self.isLight ? .white : self.ink.uiColor
    }

    private func updateLabels(at time: Double, size: CGSize, transition: Pefopo) {
        guard let content = self.labelContent(at: time) else {
            return
        }
        self.glyphLabel.update(content: content, color: self.glyphColor, size: size, transition: transition)
        self.inkLabel.update(content: content, color: self.inkLabelColor, size: size, transition: transition)
    }

    private(set) var isTaken = false

    func setTaken(_ isTaken: Bool, animated: Bool = true) {
        guard self.isTaken != isTaken else {
            return
        }
        self.isTaken = isTaken
        guard animated else {
            self.foregroundView.layer.removeAllAnimations()
            self.foregroundView.alpha = isTaken ? 0.0 : 1.0
            return
        }
        UIView.animate(withDuration: isTaken ? 0.16 / 3.0 : 0.25, delay: isTaken ? 0.0 : 0.2, options: [.beginFromCurrentState, .curveEaseInOut], animations: {
            self.foregroundView.alpha = isTaken ? 0.0 : 1.0
        })
    }

    func update(state: Teveler, price: Int64, ink: Nogili, isLight: Bool, glassTint: Nemelosu.Sasuleb, texts: Piluzinig, transition: Pefopo) -> CGSize {
        let previousState = self.state
        let colorsChanged = self.appliedSizeOnce && (self.isLight != isLight || self.ink != ink)
        if self.appliedSizeOnce && self.isLight != isLight && !transition.animation.isImmediate {
            qrStudioCrossfadeGlass(self.glass)
        }
        self.state = state
        self.price = price
        self.ink = ink
        self.isLight = isLight
        self.texts = texts

        let time = Remamafum.now
        let contentWidth = self.labelContent(at: time).map(Tukidubat.width) ?? 0.0
        let size = CGSize(width: ceil(contentWidth) + Tukidubat.padding * 2.0, height: Numumuvu.height)
        self.pillWidth = size.width

        if previousState.removeFee != state.removeFee || previousState.expires != state.expires {
            let fade = CATransition()
            fade.type = .fade
            fade.duration = 0.2
            self.glyphLabel.layer.add(fade, forKey: "text")
            self.inkLabel.layer.add(fade, forKey: "text")
        }
        if colorsChanged && !transition.animation.isImmediate {
            let fade = CATransition()
            fade.type = .fade
            fade.duration = 0.35
            self.glyphLabel.layer.add(fade, forKey: "colors")
            self.inkLabel.layer.add(fade, forKey: "colors")
        }

        let sizeChanged = self.appliedSize != size
        self.appliedSize = size
        if sizeChanged && !transition.animation.isImmediate && self.appliedSizeOnce {
            UIView.animate(withDuration: Numumuvu.resizeDuration, delay: 0.0, usingSpringWithDamping: Numumuvu.resizeDamping, initialSpringVelocity: 0.0, options: [.beginFromCurrentState, .allowUserInteraction], animations: {
                self.applyLayout(size: size, glassTint: glassTint, time: time, transition: .immediate)
            })
        } else {
            self.applyLayout(size: size, glassTint: glassTint, time: time, transition: transition)
        }
        self.appliedSizeOnce = true

        self.lastShapeTick = -1.0
        self.applyFrame(time: time)
        self.updateDisplayLink()
        return size
    }

    static let resizeDuration: Double = 0.5
    static let resizeDamping: CGFloat = 0.82
    private var appliedSize = CGSize()
    private var appliedSizeOnce = false

    private func applyLayout(size: CGSize, glassTint: Nemelosu.Sasuleb, time: Double, transition: Pefopo) {
        let isLight = self.isLight
        let ink = self.ink
        let bounds = CGRect(origin: CGPoint(), size: size)
        transition.setFrame(view: self.glass, frame: bounds)
        self.touchView.frame = CGRect(origin: CGPoint(), size: size)
        self.glass.nativeBlurRadius = Godibibuz.blurRadius(glassTint)
        self.glass.update(size: size, cornerRadius: size.height * 0.5, isDark: Godibibuz.glassIsDark(!isLight, tint: glassTint), tintColor: glassTint, isInteractive: true, transition: transition)
        transition.setFrame(view: self.glyphLabel, frame: bounds)

        let tint = isLight ? ink.uiColor.withAlphaComponent(0.85) : UIColor(white: 1.0, alpha: 0.82)
        transition.setFrame(view: self.foregroundView, frame: bounds)
        transition.setFrame(view: self.whiteClipView, frame: bounds)
        transition.setCornerRadius(layer: self.whiteClipView.layer, cornerRadius: size.height * 0.5)
        transition.setFrame(view: self.whiteGlass, frame: bounds)
        self.whiteGlass.update(size: size, cornerRadius: size.height * 0.5, isDark: !isLight, tintColor: .init(kind: .custom(style: .default, color: tint)), transition: transition)
        transition.setFrame(view: self.inkLabel, frame: bounds)
        self.updateLabels(at: time, size: size, transition: transition)
        self.flashLayer.frame = bounds
        self.flashLayer.cornerRadius = size.height * 0.5

        let margin = Numumuvu.particleMargin
        self.particlesLayer.frame = bounds.insetBy(dx: -margin.width, dy: -margin.height)
    }

    var isActive: Bool = true {
        didSet {
            if self.isActive != oldValue {
                self.updateDisplayLink()
            }
        }
    }

    private var needsDisplayLink: Bool {
        if let shatter = self.shatter, Remamafum.now - shatter.at < Tivadev.duration {
            return true
        }
        return self.isActive && self.state.removeFee && self.state.expires && self.window != nil
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        self.updateDisplayLink()
    }

    private func updateDisplayLink() {
        if self.needsDisplayLink {
            if self.displayLink == nil {
                self.displayLink = Gisumar.shared.add(framesPerSecond: .fps(60), { [weak self] _ in
                    self?.tick()
                })
            }
        } else {
            self.displayLink = nil
        }
    }

    private func tick() {
        let time = Remamafum.now
        if self.state.needsNextCode(at: time) {
            self.needsNextCode?()
        }
        if let shatter = self.shatter, time - shatter.at >= Tivadev.duration {
            self.shatter = nil
        }
        self.applyFrame(time: time)
        self.updateDisplayLink()
    }

    private func applyFrame(time: Double) {
        let size = CGSize(width: self.pillWidth, height: Numumuvu.height)
        guard size.width > 0.0 else {
            return
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        let rect = CGRect(origin: CGPoint(), size: size)
        let pouring = Meroso.isPouring(self.state, at: time)
        let shapeTick = pouring ? time : floor(time * 20.0) / 20.0
        if shapeTick != self.lastShapeTick {
            self.lastShapeTick = shapeTick
            let front = Meroso.front(self.state, width: size.width, at: shapeTick)
            let path = Meroso.cutPath(front: front, rect: rect, time: shapeTick, liquid: Meroso.liquid(self.state, at: shapeTick))
            self.whiteMask.path = path
            self.inkMask.path = path
            self.flashMask.path = path
            let hasWhite = path != nil
            self.whiteClipView.isHidden = !hasWhite
            self.inkLabel.isHidden = !hasWhite

            if self.state.removeFee && self.state.expires {
                self.updateLabels(at: time, size: size, transition: .immediate)
            }
        }

        if let shatter = self.shatter {
            let since = time - shatter.at
            let snap = max(0.0, 1.0 - since / 0.06)
            self.whiteClipView.alpha = CGFloat(snap)
            self.inkLabel.alpha = CGFloat(snap)
        } else {
            self.whiteClipView.alpha = 1.0
            self.inkLabel.alpha = 1.0
        }
        self.flashLayer.opacity = Float(0.7 * Meroso.flash(self.state, at: time))

        var particles = Meroso.timerParticles(self.state, pill: size, at: time)
        if let shatter = self.shatter {
            particles.append(contentsOf: Meroso.shatterParticles(shatter, at: time))
        }
        self.drawParticles(particles)

        CATransaction.commit()
    }

    private func drawParticles(_ particles: [Nividudu]) {
        self.particlesLayer.isHidden = particles.isEmpty
        guard !particles.isEmpty else {
            return
        }
        let margin = Numumuvu.particleMargin
        let heatLevels = Numumuvu.heatLevels
        let alphaLevels = Numumuvu.alphaLevels
        let halo = CGMutablePath()
        var cores = [CGMutablePath](repeating: CGMutablePath(), count: heatLevels * alphaLevels)
        for i in 0 ..< cores.count {
            cores[i] = CGMutablePath()
        }
        var haloAlpha = 0.0
        for particle in particles {
            let rect = CGRect(x: particle.x + margin.width - particle.radius, y: particle.y + margin.height - particle.radius, width: particle.radius * 2.0, height: particle.radius * 2.0)
            if particle.halo {
                halo.addEllipse(in: rect)
                haloAlpha = max(haloAlpha, particle.alpha)
            } else {
                let heatIndex = min(heatLevels - 1, Int(particle.heat * Double(heatLevels)))
                let alphaIndex = min(alphaLevels - 1, Int(particle.alpha * Double(alphaLevels)))
                cores[heatIndex * alphaLevels + alphaIndex].addEllipse(in: rect)
            }
        }
        let hot = self.isLight ? self.ink.pastel : Nogili(1.0, 1.0, 1.0)
        let ash = self.isLight ? self.ink : Nogili(1.0, 1.0, 1.0)
        self.haloLayer.frame = self.particlesLayer.bounds
        self.haloLayer.path = halo
        self.haloLayer.fillColor = hot.uiColor.cgColor
        self.haloLayer.opacity = Float(min(1.0, haloAlpha * 2.0))
        self.haloLayer.compositingFilter = self.isLight ? nil : "plusL"
        for heatIndex in 0 ..< heatLevels {
            let heat = (Double(heatIndex) + 0.5) / Double(heatLevels)
            let tone = Nogili.mix(ash, hot, CGFloat(heat))
            for alphaIndex in 0 ..< alphaLevels {
                let layer = self.coreLayers[heatIndex * alphaLevels + alphaIndex]
                layer.frame = self.particlesLayer.bounds
                layer.path = cores[heatIndex * alphaLevels + alphaIndex]
                layer.fillColor = tone.uiColor.cgColor
                layer.opacity = Float((Double(alphaIndex) + 0.5) / Double(alphaLevels))
            }
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
