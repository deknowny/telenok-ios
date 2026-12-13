# Telenok modules

The Telenok libraries live alongside the libraries inherited from Telegram iOS. Each library's
`BUILD` file declares its targets and dependencies. Many packages have `Core/` or `Model/` for
logic, `UI/` for presentation, and `Tests/` for their tests.

| Subsystem | Where to start |
| --- | --- |
| App entry, sessions and links | [TlkEntry](TlkEntry/), [TlkAccess](TlkAccess/), [TlkAccessLink](TlkAccessLink/), [TelenokGuest](TelenokGuest/) |
| Channel feed | [TelenokFeed](TelenokFeed/), [TelenokFeedProtocol](TelenokFeedProtocol/), [TlkFeedCore](TlkFeedCore/), [TlkFeedMedia](TlkFeedMedia/) |
| Data and contacts | [TlkModel](TlkModel/), [TlkDB](TlkDB/), [TlkSqlite](TlkSqlite/), [TlkCircle](TlkCircle/), [TlkPhoneNumbers](TlkPhoneNumbers/) |
| Network and nearby messaging | [MTProtoRustEngine](MTProtoRustEngine/), [TlkNetContext](TlkNetContext/), [TlkNetBackup](TlkNetBackup/), [TlkNetworkUsage](TlkNetworkUsage/), [TlkProxySecret](TlkProxySecret/), [TlkNearby](TlkNearby/), [TlkMux](TlkMux/) |
| Calls and cryptography | [TelenokCallPQ](TelenokCallPQ/), [TelenokCallRelay](TelenokCallRelay/), [TelenokRustCalls](TelenokRustCalls/), [TelenokRustTde2e](TelenokRustTde2e/), [TelenokSecretChatPQ](TelenokSecretChatPQ/), [TlkWireCrypto](TlkWireCrypto/) |
| Media and attachments | [TelenokRustMedia](TelenokRustMedia/), [TelenokNativeMedia](TelenokNativeMedia/), [TelenokStrip](TelenokStrip/), [TlkFiles](TlkFiles/), [TlkLens](TlkLens/), [TlkMediaPick](TlkMediaPick/), [TlkImageDecode](TlkImageDecode/), [TlkGifVideo](TlkGifVideo/), [TlkLiveUpload](TlkLiveUpload/), [TlkVideoPreset](TlkVideoPreset/) |
| Screens and shared UI | [TlkKit](TlkKit/), [TlkLegacyBridge](TlkLegacyBridge/), [TlkProfile](TlkProfile/), [TlkStory](TlkStory/), [TlkCaptionPanel](TlkCaptionPanel/), [TlkHud](TlkHud/), [TlkMicGesture](TlkMicGesture/), [TlkMotion](TlkMotion/), [TlkRing](TlkRing/), [TlkSlider](TlkSlider/), [TlkWallpaperDim](TlkWallpaperDim/) |
| Shared utilities | [TlkSyntax](TlkSyntax/), [TlkUtils](TlkUtils/) |
| Performance measurements | [TelenokBench](TelenokBench/) |
