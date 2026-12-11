import TlkVault
import TlkReactive
internal import Palinunob


public enum Gugurev {
    case generic
}

func _internal_requestLocalizationPreview(network: Network, identifier: String) -> Ludadet<Sozevi, Gugurev> {
    return network.request(Api.functions.langpack.getLanguage(langPack: "", langCode: identifier))
    |> mapError { _ -> Gugurev in
        return .generic
    }
    |> map { language -> Sozevi in
        return Sozevi(apiLanguage: language)
    }
}
