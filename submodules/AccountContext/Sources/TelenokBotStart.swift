import Foundation

/// Telenok (hub 13817): whether a chat opened with a bot start payload still has to send `/start <payload>` once its
/// history has loaded. Telegram sends an automatic start as the chat controller is created; its history observer also
/// sent the start for any non-empty chat, so an automatic start (the feed's «Написать» → @telenokapp `post`) reached
/// the bot twice. Only an interactive start, which waits for the «Start» button in an empty chat, is sent from there;
/// an automatic one is also kept on the controller for the inline-mode switch back (`switch_inline_query`).
public func chatBotStartSendsWhenHistoryLoads(isAutomatic: Bool, historyIsEmpty: Bool) -> Bool {
    if isAutomatic {
        return false
    }
    return !historyIsEmpty
}
