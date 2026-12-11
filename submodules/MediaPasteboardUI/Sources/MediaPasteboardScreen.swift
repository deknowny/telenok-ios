import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkLook
import TlkKernel
import Betogeto
import Divotuk
import TlkAccountHub

public func mediaPasteboardScreen(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    peer: Borusedu,
    subjects: [Gililunuk.Subject.Media],
    presentMediaPicker: @escaping (_ subject: Gililunuk.Subject, _ saveEditedPhotos: Bool, _ bannedSendPhotos: (Int32, Bool)?, _ bannedSendVideos: (Int32, Bool)?, _ present: @escaping (Gililunuk, Ronaka?) -> Void) -> Void,
    getSourceRect: (() -> CGRect?)? = nil,
    customEmojiAvailable: Bool = true
) -> ViewController {
    let controller = Memeguk(
        context: context,
        updatedPresentationData: updatedPresentationData,
        style: .glass,
        chatLocation: .peer(id: peer.id),
        buttons: [.standalone],
        initialButton: .standalone,
        customEmojiAvailable: customEmojiAvailable
    )
    controller.requestController = { _, present in
        presentMediaPicker(.media(subjects), false, nil, nil, { mediaPicker, mediaPickerContext in
            present(mediaPicker, mediaPickerContext)
        })
        return true
    }
    controller.updateSelectionCount(subjects.count)
    controller.getSourceRect = getSourceRect
    return controller
}
