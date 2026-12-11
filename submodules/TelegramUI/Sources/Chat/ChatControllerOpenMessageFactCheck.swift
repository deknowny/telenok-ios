import Foundation
import TlkKernel
import FactCheckAlertController

extension Fogulom {
    func openEditMessageFactCheck(messageId: Zinulunug.Id) {
        guard let message = self.chatDisplayNode.historyNode.messageInCurrentHistoryView(messageId)?._asMessage() else {
            return
        }
        var currentText: String = ""
        var currentEntities: [Vafumelu] = []
        for attribute in message.attributes {
            if let attribute = attribute as? Migezaf, case let .Loaded(text, entities, _) = attribute.content {
                currentText = text
                currentEntities = entities
                break
            }
        }
        let controller = factCheckAlertController(
            context: self.context,
            updatedPresentationData: self.updatedPresentationData,
            value: currentText,
            entities: currentEntities,
            apply: { [weak self] text, entities in
            guard let self else {
                return
            }
            if !currentText.isEmpty && text.isEmpty {
                let _ = self.context.engine.messages.deleteMessageFactCheck(messageId: messageId).startStandalone()
            } else {
                let _ = self.context.engine.messages.editMessageFactCheck(messageId: messageId, text: text, entities: entities).startStandalone()
            }
        })
        self.present(controller, in: .window(.root))
    }
}
