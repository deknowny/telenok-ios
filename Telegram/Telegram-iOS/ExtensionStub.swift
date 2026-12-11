// The binary of the Share and NotificationService extensions (Telegram/BUILD, :ExtensionStub).
//
// It holds no code: the extensions' code is linked into TelegramUIFramework, which the extension
// links. The entry point is Foundation's NSExtensionMain (rules_apple passes `-e _NSExtensionMain`),
// and it finds NSExtensionPrincipalClass (ShareRootController, NotificationService) by its ObjC name
// in every image of the process. So the extension imports no symbol of the framework, and the
// framework exports none (no Swift type, ObjC class or C symbol of the app in any symbol table).

// Swift, not Objective-C (objc-swift 13): the file stays empty, the stock-free stub is a swift_library.
