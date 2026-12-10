import Foundation
import UIKit
import SwiftUI
import TlkReactive
import TlkKernel
import TelenokFeedProtocol

/// Telenok's feed in the fork: the «Лента» tab's title and icon and the server's settings page. The feed itself is the
/// reader's subscriptions, read on the device (TelenokFeedScreen; OD-340: no recommendations, no «Новое»).
public enum TelenokFeed {
    public static func tabTitle(languageCode: String) -> String {
        return languageCode.hasPrefix("ru") || languageCode.hasPrefix("uk") || languageCode.hasPrefix("be") ? "Лента" : "Feed"
    }

    /// The old Телёнок's tab icon (TKTabIcons, «Лента»): a card with a second one peeking above it, two text lines
    /// inside; selected, the card is filled and the lines cut out. A template image on the tab bar's 30 pt box.
    public static func tabIcon(selected: Bool) -> UIImage {
        let size = CGSize(width: 30.0, height: 30.0)
        let format = UIGraphicsImageRendererFormat.preferred()
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { rendererContext in
            let c = rendererContext.cgContext
            // The 28 pt grid of the old kit, centred in the 30 pt box.
            c.translateBy(x: 1.0, y: 1.0)
            c.setLineWidth(2.2)
            c.setLineCap(.round)
            c.setLineJoin(.round)
            c.setStrokeColor(UIColor.black.cgColor)
            c.setFillColor(UIColor.black.cgColor)

            c.move(to: CGPoint(x: 8.5, y: 4.0))
            c.addLine(to: CGPoint(x: 19.5, y: 4.0))
            c.strokePath()

            let card = UIBezierPath(roundedRect: CGRect(x: 4.5, y: 8.0, width: 19.0, height: 16.5), cornerRadius: 5.5).cgPath
            let lines = CGMutablePath()
            lines.move(to: CGPoint(x: 9.0, y: 14.0))
            lines.addLine(to: CGPoint(x: 19.0, y: 14.0))
            lines.move(to: CGPoint(x: 9.0, y: 18.5))
            lines.addLine(to: CGPoint(x: 15.0, y: 18.5))

            if selected {
                c.addPath(card)
                c.fillPath()
                c.setBlendMode(.clear)
                c.addPath(lines)
                c.strokePath()
                c.setBlendMode(.normal)
            } else {
                c.addPath(card)
                c.strokePath()
                c.addPath(lines)
                c.strokePath()
            }
        }
        return image.withRenderingMode(.alwaysTemplate)
    }

    /// «Сервер ленты» (debug builds; a release build ignores the address, TelenokFeedSettings): the feed server's
    /// address, https only, in a SwiftUI page.
    public static func makeSettingsController(onChange: @escaping () -> Void) -> UIViewController {
        let navigation = UINavigationController()
        let controller = UIHostingController(rootView: TelenokFeedSettingsView(onChange: onChange, close: { [weak navigation] in
            navigation?.dismiss(animated: true)
        }))
        controller.title = "Сервер ленты"
        navigation.viewControllers = [controller]
        return navigation
    }
}

private struct TelenokFeedSettingsView: View {
    let onChange: () -> Void
    let close: () -> Void

    @State private var address: String = TelenokFeedSettings.serverAddress
    @State private var check: String?
    @State private var isChecking = false

    var body: some View {
        Form {
            Section {
                TextField("https://feed.example.com", text: self.$address)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text("Адрес")
            } footer: {
                Text("Сервер Телёнка выдаёт доступ к ретранслятору звонков и получает раз в час статистику соединения (по умолчанию \(TelenokFeedAPI.defaultServer.absoluteString)). Только https. Сама лента — посты ваших каналов из Telegram, собирается на устройстве.")
            }
            Section {
                Button(self.isChecking ? "Проверяю…" : "Проверить") {
                    self.runCheck()
                }
                .disabled(self.isChecking || self.address.trimmingCharacters(in: .whitespaces).isEmpty)
            } footer: {
                if let check = self.check {
                    Text(check)
                }
            }
        }
        .navigationTitle("Сервер ленты")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Отмена") {
                    self.close()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Готово") {
                    TelenokFeedSettings.setServerURL(self.address)
                    self.onChange()
                    self.close()
                }
            }
        }
    }

    /// `GET /healthz` of the typed address.
    private func runCheck() {
        guard let base = TelenokFeedSettings.httpsURL(self.address) else {
            self.check = "Это не адрес https."
            return
        }
        self.isChecking = true
        self.check = nil
        var request = URLRequest(url: base.appendingPathComponent("healthz"))
        request.timeoutInterval = 10.0
        URLSession.shared.dataTask(with: request, completionHandler: { _, response, error in
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let text: String
            if let error {
                text = "Не отвечает: \(error.localizedDescription)"
            } else if status == 200 {
                text = "Сервер отвечает."
            } else {
                text = "Ответ HTTP \(status)."
            }
            DispatchQueue.main.async {
                self.isChecking = false
                self.check = text
            }
        }).resume()
    }
}
