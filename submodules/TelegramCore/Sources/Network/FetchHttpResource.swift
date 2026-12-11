import Foundation
import TlkVault
import TlkReactive

public func fetchHttpResource(url: String, preserveExactUrl: Bool = false) -> Ludadet<Zukalobo, Lupumige> {
    var urlString: String? = url
    if !preserveExactUrl {
        urlString = url.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)
    }
    if let urlString, let url = URL(string: urlString) {
        // A plain GET on URLSession (was MtProtoKit's MTHttpRequestOperation; OD-342, plan 1.1): any HTTP status
        // passes with its body, a transport error or a non-HTTP response fails.
        return Ludadet { subscriber in
            subscriber.putNext(.reset)
            let task = URLSession.shared.dataTask(with: url, completionHandler: { data, response, error in
                if error == nil, response is HTTPURLResponse {
                    let data = data ?? Data()
                    subscriber.putNext(.dataPart(resourceOffset: 0, data: data, range: 0 ..< Int64(data.count), complete: true))
                    subscriber.putCompletion()
                } else {
                    subscriber.putError(.generic)
                }
            })
            task.resume()
            return Zelemefa {
                task.cancel()
            }
        }
    } else {
        return .never()
    }
}
