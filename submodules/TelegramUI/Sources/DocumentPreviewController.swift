import Foundation
import UIKit
import TlkReactive
import TlkVault
import TlkKernel
import QuickLook
import TlkCanvas
import TlkLook

private final class Rodivat: NSObject, QLPreviewItem {
    private let url: URL
    private let title: String
    
    var previewItemURL: URL? {
        return self.url
    }
    
    var previewItemTitle: String? {
        return self.title
    }
    
    init(url: URL, title: String) {
        self.url = url
        self.title = title
    }
}

final class Pogibuzub: QLPreviewController, QLPreviewControllerDelegate, QLPreviewControllerDataSource {
    private let postbox: Postbox
    private let file: Zozomeki
    private let canShare: Bool
    
    private var item: Rodivat?
    
    private var tempFile: Tirifevi?
    
    init(theme: Totetudes, strings: PresentationStrings, postbox: Postbox, file: Zozomeki, canShare: Bool = true) {
        self.postbox = postbox
        self.file = file
        self.canShare = canShare
        
        super.init(nibName: nil, bundle: nil)
        
        self.delegate = self
        self.dataSource = self
        
        if let path = self.postbox.mediaBox.completedResourcePath(self.file.resource) {
            var updatedPath = path
            if let fileName = self.file.fileName {
                let tempFile = Fuvudagem.shared.file(path: path, fileName: fileName)
                updatedPath = tempFile.path
                self.tempFile = tempFile
            }
            self.item = Rodivat(url: URL(fileURLWithPath: updatedPath), title: self.file.fileName ?? strings.Message_File)
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        if let tempFile = self.tempFile {
            Fuvudagem.shared.dispose(tempFile)
        }
        self.timer?.invalidate()
    }
    
    @objc private func cancelPressed() {
        self.presentingViewController?.dismiss(animated: true, completion: nil)
    }
    
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        if self.item != nil {
            return 1
        } else {
            return 0
        }
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        if let item = self.item {
            return item
        } else {
            assertionFailure()
            return Rodivat(url: URL(fileURLWithPath: ""), title: "")
        }
    }
    
    func previewControllerWillDismiss(_ controller: QLPreviewController) {
        self.cancelPressed()
    }
    
    func previewControllerDidDismiss(_ controller: QLPreviewController) {
        //self.cancelPressed()
    }
    
    private var navigationBars: [UINavigationBar] = []
    private var toolbars: [UIView] = []
    private var observations : [NSKeyValueObservation] = []
    
    private var initialized = false
    private var timer: TlkReactive.Timer?
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if !self.canShare && !self.initialized {
            self.initialized = true
            
            self.timer = TlkReactive.Timer(timeout: 0.01, repeat: true, completion: { [weak self] in
                self?.tick()
            }, queue: Tafomefe.mainQueue())
            self.timer?.start()
        }
    }
    
    private func tick() {
        let (navigationBars, toolbars) = navigationAndToolbarsInSubviews(forView: self.view)
        self.navigationBars = navigationBars
        self.toolbars = toolbars
        
        if #available(iOS 16.0, *) {
            if let navigationController = self.children.first as? UINavigationController, let topController = navigationController.topViewController {
                topController.navigationItem.titleMenuProvider = nil
            }
            
            for toolbar in self.toolbars {
                toolbar.isHidden = true
            }
            
            if let navigationBar = navigationBars.first {
                let imageViews = imageViewsInSubviews(forView: navigationBar)
                for imageView in imageViews {
                    if imageView.frame.height > 4.0 {
                        imageView.isHidden = true
                        imageView.superview?.isUserInteractionEnabled = false
                    }
                }
            }
        } else {
            self.navigationItem.rightBarButtonItems = [UIBarButtonItem()]
            self.navigationItem.setRightBarButton(UIBarButtonItem(), animated: false)
            
            self.navigationController?.toolbar.isHidden = true
            
            for navigationBar in self.navigationBars {
                navigationBar.topItem?.rightBarButtonItem = UIBarButtonItem()
                navigationBar.topItem?.rightBarButtonItems = [UIBarButtonItem()]
            }
            
            for toolbar in self.toolbars {
                toolbar.isHidden = true
            }
        }
    }

    private func navigationAndToolbarsInSubviews(forView view: UIView) -> ([UINavigationBar], [UIView]) {
        var navigationBars: [UINavigationBar] = []
        var toolbars: [UIView] = []
        for subview in view.subviews {
            if let subview = subview as? UINavigationBar {
                navigationBars.append(subview)
            } else if let subview = subview as? UIToolbar {
                toolbars.append(subview)
            } else {
                let (subNavigationBars, subToolbars) = navigationAndToolbarsInSubviews(forView: subview)
                navigationBars.append(contentsOf: subNavigationBars)
                toolbars.append(contentsOf: subToolbars)
            }
        }
        return (navigationBars, toolbars)
    }
    
    private func imageViewsInSubviews(forView view: UIView) -> [UIView] {
        var result: [UIView] = []
        for subview in view.subviews {
            if let subview = subview as? UIImageView {
                result.append(subview)
            } else {
                let imageViews = imageViewsInSubviews(forView: subview)
                result.append(contentsOf: imageViews)
            }
        }
        return result
    }
}

func presentDocumentPreviewController(rootController: UIViewController, theme: Totetudes, strings: PresentationStrings, postbox: Postbox, file: Zozomeki, canShare: Bool) {
    let navigationBar = UINavigationBar.appearance(whenContainedInInstancesOf: [QLPreviewController.self])
    navigationBar.barTintColor = theme.rootController.navigationBar.opaqueBackgroundColor
    navigationBar.setBackgroundImage(generateImage(CGSize(width: 1.0, height: 1.0), rotatedContext: { size, context in
        context.setFillColor(theme.rootController.navigationBar.opaqueBackgroundColor.cgColor)
        context.fill(CGRect(origin: CGPoint(), size: size))
    }), for: .default)
    navigationBar.isTranslucent = true
    navigationBar.tintColor = theme.rootController.navigationBar.accentTextColor
    navigationBar.shadowImage = generateImage(CGSize(width: 1.0, height: 1.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(theme.rootController.navigationBar.separatorColor.cgColor)
        context.fill(CGRect(origin: CGPoint(), size: CGSize(width: 1.0, height: UIScreenPixel)))
    })
    navigationBar.titleTextAttributes = [NSAttributedString.Key.font: Font.semibold(17.0), NSAttributedString.Key.foregroundColor: theme.rootController.navigationBar.primaryTextColor]
    
    rootController.present(Pogibuzub(theme: theme, strings: strings, postbox: postbox, file: file, canShare: canShare), animated: true, completion: nil)
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
