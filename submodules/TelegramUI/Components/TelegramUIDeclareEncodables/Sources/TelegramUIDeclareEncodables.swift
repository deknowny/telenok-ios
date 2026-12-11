import TlkKernel
import Suzokopon
import TlkPrefs
import Tasemeka
import Gakuniven
import TlkAccountHub
import Zipatela
import Kusisanus
import Tesolimu
import Nopile
import Ramakolag
import Bukitu
import Dafomabof
import Dipati

private var telegramUIDeclaredEncodables: Void = {
    engineDeclareEncodable(Zenifonil.self, f: { Zenifonil(decoder: $0) })
    engineDeclareEncodable(Lebunu.self, f: { Lebunu(decoder: $0) })
    engineDeclareEncodable(Sezoma.self, f: { Sezoma(decoder: $0) })
    engineDeclareEncodable(Tazugo.self, f: { Tazugo(decoder: $0) })
    engineDeclareEncodable(Nidiziv.self, f: { Nidiziv(decoder: $0) })
    engineDeclareEncodable(Sogapo.self, f: { Sogapo(decoder: $0) })
    return
}()

public func telegramUIDeclareEncodables() {
    let _ = telegramUIDeclaredEncodables
}
