import Foundation

// The call key's emoji alphabet and how a key hash picks from it; replaces the CallsEmoji ObjC module (stage 1 of
// t-telenok-ios-objc-swift-1). The table and the picking rule must stay exactly as they were: both sides of a call
// compare these emoji, so a client that picks differently shows the other side a different key.

/// The 333 emoji a call key is shown with, in the protocol's order.
public let tlkCallKeyEmojiAlphabet: [String] = [
    "😉", "😍", "😛", "😭", "😱", "😡", "😎", "😴", "😵", "😈", "😬", "😇", "😏", "👮", "👷", "💂",
    "👶", "👨", "👩", "👴", "👵", "😻", "😽", "🙀", "👺", "🙈", "🙉", "🙊", "💀", "👽", "💩", "🔥",
    "💥", "💤", "👂", "👀", "👃", "👅", "👄", "👍", "👎", "👌", "👊", "✌️", "✋️", "👐", "👆", "👇",
    "👉", "👈", "🙏", "👏", "💪", "🚶", "🏃", "💃", "👫", "👪", "👬", "👭", "💅", "🎩", "👑", "👒",
    "👟", "👞", "👠", "👕", "👗", "👖", "👙", "👜", "👓", "🎀", "💄", "💛", "💙", "💜", "💚", "💍",
    "💎", "🐶", "🐺", "🐱", "🐭", "🐹", "🐰", "🐸", "🐯", "🐨", "🐻", "🐷", "🐮", "🐗", "🐴", "🐑",
    "🐘", "🐼", "🐧", "🐥", "🐔", "🐍", "🐢", "🐛", "🐝", "🐜", "🐞", "🐌", "🐙", "🐚", "🐟", "🐬",
    "🐋", "🐐", "🐊", "🐫", "🍀", "🌹", "🌻", "🍁", "🌾", "🍄", "🌵", "🌴", "🌳", "🌞", "🌚", "🌙",
    "🌎", "🌋", "⚡️", "☔️", "❄️", "⛄️", "🌀", "🌈", "🌊", "🎓", "🎆", "🎃", "👻", "🎅", "🎄", "🎁",
    "🎈", "🔮", "🎥", "📷", "💿", "💻", "☎️", "📡", "📺", "📻", "🔉", "🔔", "⏳", "⏰", "⌚️", "🔒",
    "🔑", "🔎", "💡", "🔦", "🔌", "🔋", "🚿", "🚽", "🔧", "🔨", "🚪", "🚬", "💣", "🔫", "🔪", "💊",
    "💉", "💰", "💵", "💳", "✉️", "📫", "📦", "📅", "📁", "✂️", "📌", "📎", "✒️", "✏️", "📐", "📚",
    "🔬", "🔭", "🎨", "🎬", "🎤", "🎧", "🎵", "🎹", "🎻", "🎺", "🎸", "👾", "🎮", "🃏", "🎲", "🎯",
    "🏈", "🏀", "⚽️", "⚾️", "🎾", "🎱", "🏉", "🎳", "🏁", "🏇", "🏆", "🏊", "🏄", "☕️", "🍼", "🍺",
    "🍷", "🍴", "🍕", "🍔", "🍟", "🍗", "🍱", "🍚", "🍜", "🍡", "🍳", "🍞", "🍩", "🍦", "🎂", "🍰",
    "🍪", "🍫", "🍭", "🍯", "🍎", "🍏", "🍊", "🍋", "🍒", "🍇", "🍉", "🍓", "🍑", "🍌", "🍐", "🍍",
    "🍆", "🍅", "🌽", "🏡", "🏥", "🏦", "⛪️", "🏰", "⛺️", "🏭", "🗻", "🗽", "🎠", "🎡", "⛲️", "🎢",
    "🚢", "🚤", "⚓️", "🚀", "✈️", "🚁", "🚂", "🚋", "🚎", "🚌", "🚙", "🚗", "🚕", "🚛", "🚨", "🚔",
    "🚒", "🚑", "🚲", "🚠", "🚜", "🚦", "⚠️", "🚧", "⛽️", "🎰", "🗿", "🎪", "🎭", "🇯🇵", "🇰🇷", "🇩🇪",
    "🇨🇳", "🇺🇸", "🇫🇷", "🇪🇸", "🇮🇹", "🇷🇺", "🇬🇧", "1️⃣", "2️⃣", "3️⃣", "4️⃣", "5️⃣", "6️⃣", "7️⃣", "8️⃣", "9️⃣",
    "0️⃣", "🔟", "❗️", "❓", "♥️", "♦️", "💯", "🔗", "🔱", "🔴", "🔵", "🔶", "🔷",
]

/// A random emoji of the alphabet, for the placeholder animation before the key is known.
public func tlkRandomCallKeyEmoji() -> String {
    return tlkCallKeyEmojiAlphabet.randomElement()!
}

/// The first `count` emoji of a 32-byte key hash: each takes 8 bytes as a big-endian number with the top bit cleared,
/// modulo the alphabet's size. Any other length gives no emoji; `count` is at most 4 (32 / 8).
public func tlkCallKeyEmoji(hash: Data, count: Int) -> [String] {
    let bytes = [UInt8](hash)
    if bytes.count != 32 {
        return []
    }
    var result: [String] = []
    for i in 0 ..< max(0, count) {
        let offset = i * 8
        if offset + 8 > bytes.count {
            break
        }
        var number: UInt64 = UInt64(bytes[offset] & 0x7f)
        for j in 1 ..< 8 {
            number = (number << 8) | UInt64(bytes[offset + j])
        }
        let position = Int(number % UInt64(tlkCallKeyEmojiAlphabet.count))
        result.append(tlkCallKeyEmojiAlphabet[position])
    }
    return result
}
