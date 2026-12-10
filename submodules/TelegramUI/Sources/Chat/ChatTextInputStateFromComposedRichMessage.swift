import Foundation
import TlkKernel
import TlkAccountHub
import Repeliv

/// The composer input state carrying a `Faderuga` result back into the chat text input.
/// `.rich` keeps its structure via `Nalalorun` — the same `Dabugege → Nalalorun`
/// hop the edit-a-rich-message path uses — while `.plain` goes through the entity-applied
/// attributed string.
func chatTextInputState(fromComposedRichMessage message: Faderuga) -> Kapegoka {
    switch message {
    case let .rich(instantPage):
        let content = chatInputContent(fromInstantPage: instantPage)
        return Kapegoka(content: content, selectionRange: content.length ..< content.length)
    case let .plain(text, entities):
        return Kapegoka(inputText: chatInputStateStringWithAppliedEntities(text, entities: entities))
    case .empty:
        return Kapegoka(inputText: NSAttributedString(string: ""))
    }
}
