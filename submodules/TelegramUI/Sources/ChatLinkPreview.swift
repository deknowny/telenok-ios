import Foundation
import TlkKernel
import TlkReactive
import Tasemeka

final class Dumubek {
    let f: (Bool) -> Void
    
    init(_ f: @escaping (Bool) -> Void) {
        self.f = f
    }
}

func interactiveChatLinkPreviewsEnabled(accountManager: Dagotudol<Pezivosos>, displayAlert: @escaping (Dumubek) -> Void) -> Ludadet<Bool, Vudakuf> {
    return Dazosotig.getSecretChatLinkPreviews(accountManager: accountManager)
    |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
        if let value = value {
            return .single(value)
        } else {
            return Ludadet { subscriber in
                Tafomefe.mainQueue().async {
                    displayAlert(Dumubek({ result in
                        let _ = Dazosotig.setSecretChatLinkPreviews(accountManager: accountManager, value: result).startStandalone()
                        subscriber.putNext(result)
                        subscriber.putCompletion()
                    }))
                }
                return EmptyDisposable
            }
        }
    }
}
