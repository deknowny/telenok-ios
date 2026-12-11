import Foundation

// Telenok: the strings where Telegram's text names this app, in Telenok's wording.
//
// English lives in Telegram-iOS/en.lproj/Localizable.strings (the bundled language); Russian is here. Both
// override whatever a server language pack says for these keys, so a downloaded pack cannot bring "Telegram"
// back as the app's name. Other languages get the English wording for these keys. Telegram as the network,
// the account, its cloud and its services (Premium, Stars, Passport) is left as the packs say it.
// The inventory with the reasons: garvis-owner/files/rebrand/inventory.md.

let telenokBrandKeys: [String] = [
    "Tour.Title1",
    "Tour.Text1",
    "Tour.Text2",
    "Tour.Text3",
    "Tour.Text4",
    "Tour.Text5",
    "Tour.Text6",
    "Login.CodeSentInternal",
    tlkLit("2g3yfgz35kwvnmanjucsbnn4tswzfjs67cmdwtxbu2ua"),
    "Login.WillCallYou",
    "Login.CallRequestState2",
    "Login.CallRequestState3",
    "Login.SmsRequestState2",
    "Login.SmsRequestState3",
    tlkLit("t5mui23ow3se7dqyc5h3pubrxxdiwouymtlvweycepij2tddmq"),
    "ChangePhoneNumberCode.RequestingACall",
    tlkLit("td3ywtenzxn2gy5364boa3f6dyl5wt3xvnpksagtcrulg"),
    tlkLit("xgfys7xbdy6adaalm34ruoptqeg2xwq"),
    tlkLit("ga44buc7zhuuqaovbo7caylu2otog73qzty77qaa"),
    tlkLit("i5nx6f37l25jota7vatnknefbjd6x7z2xq5q"),
    tlkLit("2vcubrkg43svuxqivkpnwsoo47dcvoayqwsxvkqpvwm4xtdi"),
    tlkLit("zujwartgrlkerfj55wgxiw4ltioilc7bk336hfn2y4"),
    "Contacts.AccessDeniedHelpLandscape",
    "Contacts.AccessDeniedHelpPortrait",
    tlkLit("g3k7bx7f7ob45bjomclejnfevu63ufgzbmv6wsq"),
    tlkLit("323yxbruu6oex2rekyvsnjn4vsez3ic47gfhqtxbu2ua"),
    tlkLit("sxyvaakedhqn4odaot3iudbbdhfqg6z2sw66ebjra624yqhx5f2ys"),
    tlkLit("3swjdezwvscv3kq4cecs5pf4xku37ic256fcktxbu2ua"),
    tlkLit("gnofmki6dyow2lcpjixibthnnhz5j757rdvhi"),
    tlkLit("a7qg7nr23eptmh5d5htuxoizh6wb3okptxx55upmfru2vakggkhguo4u"),
    tlkLit("rrkfo2dauddu5dqyaexydwb7wta2ineoiwmgyez2fl6iad3qey"),
    tlkLit("nalhjo2sery6zc6iqej6jag3ztswtkwswtpae5sltfsu7bxhq2bdi74phq3a4n2knbbde2a"),
    "AccessDenied.Contacts",
    tlkLit("tl6isr4z3ph24yv464ulwv5tcidp23l2vubikeoxc5r3e"),
    tlkLit("tl6isr4z3ph24yv464ulwv5vd4apo3l2vubikeoxc5r3e"),
    "AccessDenied.MicrophoneRestricted",
    tlkLit("w2dz44xuaqnqlgqlntzrumh5qudlzxy"),
    tlkLit("j3dywemw5niarodlx2p77iky7smq22erfpaqfrhoyexuduq"),
    tlkLit("tl6isr4z3ph24yv464ulwunucqi7ou2suaklycg3dvrki"),
    tlkLit("jjlxwg3cao5yauazx4bywf5lbflmf6zkwa7a"),
    "AccessDenied.PhotosRestricted",
    tlkLit("3s5ynfzgw6wf3kqblirgdhnwvouyvksw4s6tg5hnxo4a"),
    tlkLit("j3dywemw5niarodlx2p77lsw6koqwyfmed3b7rpgya3uduq"),
    tlkLit("j3dywemw5niarodlx2p77lsw6koqwyfmedtajv7ezezevui"),
    tlkLit("3s5ynfzgw6wf3kqblirgdevyusslhks27clcm4xlwc4q"),
    "AccessDenied.VideoMessageCamera",
    "AccessDenied.VideoMessageMicrophone",
    tlkLit("sxteobkuale54od5h7pm2ljhb3hrgxzqt6k66mztdwr7wvwn4vujs"),
    tlkLit("h5nfcjimimkwcl2plmx4vwxpm35np3m3rdqhg"),
    tlkLit("tl6isr4z3ph24yv464ulwv5vd4apoy3suioksagsdv73m"),
    tlkLit("w2dz44xuaqnqlgqlntzruixovmgkvwy"),
    tlkLit("kw6usettsgdpku2wyzq2indcpi6g72yclq"),
    tlkLit("z36eppz2sgmqkgerrbw4qcsmtonl3dfpuirjmde5qn37inxkj3v3smy"),
    tlkLit("tl6isr4z3ph24yv464ulwtntdacoysl4uaty6aglcbukk"),
    tlkLit("z36eppz2sgmqkgerrbw4qb2etww2zf5jvinyocekqnv76mpojxt24nq"),
    "EnterPasscode.EnterTitle",
    tlkLit("3c3jdfzhsseuxnylkarcv744u26jxmlj5ofck6plxk4q"),
    tlkLit("kgyf4etswkr6gts4zrq66s2ekyugdzrzle"),
    tlkLit("fzmecmy4l42wc33hjy52ryxnmhz4htmhrdqhi"),
    tlkLit("l7czwb4g65yarblhv6h3rdc64ljdgzvaextbhwxcyuuulwy"),
    "PasscodeSettings.EncryptDataHelp",
    tlkLit("3gyyjhr2uosfdny4celc5ivkvotzvjtv4wnd2uxbwkwa"),
    tlkLit("fowa4b33vmofu7llyuu7zn6y6q"),
    "Update.Title",
    tlkLit("xnpiusftt2vghmpb5z6aohvye5vq"),
    tlkLit("h6wbuctgvvjxwzdazjz5pf6f4e"),
    tlkLit("ttdr7eb2u2z4una46trmhvb2daer6"),
    "Watch.AppName",
    tlkLit("io7v4fdizshp6xs625wokcz6pa7gd2ydjy"),
    tlkLit("rllbxjrc56an4jarrdk4ptz5ambby"),
    tlkLit("ffmemiyxdyog2isuke5yzyxan64on34irdqxg"),
    "Widget.AuthRequired",
    "Widget.GalleryTitle",
    "Share.AuthTitle",
    tlkLit("i63ewblfzsb6kskx45qpsbtckawxnzy7km"),
    tlkLit("g5lumjiriqrcubcujqsjnqpbnh64f2f7rdvhi"),
    tlkLit("zukg6rsoqtifjsiiz6gwkqmow4gzftglill77jvfyu"),
    tlkLit("wsczc65jeqvqdaaxplpfuehtqufkbwi"),
    tlkLit("t3lahklesk24ujamvh75rxj3daer6"),
    tlkLit("vvhyernu2xlehnpy2z7ccbfferqa"),
    "Call.PhoneCallInProgressMessage",
    "Cache.Indexing",
    "ClearCache.StorageCache",
    "ClearCache.StorageServiceFiles",
    "ClearCache.ClearCache",
    tlkLit("ezwjoquqm2umao2n53vb3hmprxuxyznsjf7klqhwq7s5j27ioywgamdoh6lya"),
    tlkLit("q5vziqbalbidhhzbyvfnsixq4cyhvj7dnyx2v247kpjlr7acckt4nwjtrmda"),
    "ShareFileTip.Text",
    "Conversation.FileHowToText",
    "Conversation.UnsupportedMedia",
    "Conversation.UnsupportedMediaPlaceholder",
    tlkLit("ztyevlbmscxacaurqjt4qe2nrohltfnpxydicdntr5qpqe5bott2iiy"),
    tlkLit("i6vekblzzsl74tsk2n26kf3elq4vn2yije"),
    tlkLit("fvgv2mqgdycgumstjy5yx772n7zon347qt6w4"),
    tlkLit("xkcy2oopdazalnimnxafwapxueg2rui"),
    tlkLit("v2xyj2a2tyf6wmrx6fm5jeohr5mh3ahvh3biozteygxgoxuurard4r4ck4mwgiscrtr3k"),
    tlkLit("ucaz6vpvdaubheiqe7bvch7zr4i27uy"),
    tlkLit("elp7z2pw66am5tqmfovvtofzsi63weozcyqpkui"),
    tlkLit("rt5iqyeyy76lq2nhxqh7szf5betpot3yu4kzst7wczv3q"),
    tlkLit("hg4quh33uynf2osx3z34fooh4u"),
    "Telenok.Settings.PrivacyPolicy",
    "Telenok.Feed.Title",
    "Telenok.Feed.EmptyText",
    "Telenok.Feed.FreshPosts",
    "Telenok.Feed.OpenChannel",
    "Telenok.Feed.ShowLess",
    "Telenok.Feed.LeaveChannelTitle",
    "Telenok.Feed.LeaveChannelAction",
    "Telenok.Feed.Report",
    "Telenok.Feed.VisualityText",
    "Telenok.Feed.VisualityEven",
    "Telenok.Feed.VisualityVisual",
    "Telenok.Feed.JoinOnAvatar",
    "Telenok.Feed.JoinUnderName",
    "Telenok.Nearby.Notice",
    "Telenok.Nearby.Title",
    "Telenok.Nearby.Point1",
    "Telenok.Nearby.Point2",
    "Telenok.Nearby.Point3",
    "Telenok.Nearby.TurnOn",
    "Telenok.Nearby.Setting",
    "Telenok.Nearby.SettingInfo",
    "Telenok.Nearby.Connection",
    "Telenok.Nearby.Sent",
    "Telenok.Nearby.StatusSearching",
    "Telenok.Nearby.StatusReady",
    "Telenok.Nearby.StatusThrough",
    "Telenok.Nearby.Phones",
    "Telenok.Nearby.Relayed",
    "Telenok.Nearby.Left",
    "Telenok.Nearby.MediaStalled",
    "Telenok.Feed.Server",
    "Telenok.Feed.Author",
    "Telenok.Feed.NoComments",
    "Telenok.Feed.HiddenComments_1",
    "Telenok.Feed.HiddenComments_any",
    "Telenok.Feed.HideHiddenComments",
    "Telenok.Appearance.MessageTails",
    tlkLit("r5kfc4laxxjvjtzxczsyhuz4vtok2j55mknhobyahovlyrdkmy"),
    "InviteText.URL",
    tlkLit("jbnxmctqcofzmebdwidnoim6djp6v6j4xaza"),
    tlkLit("eq35vr2wqtjviw7vaoqsu5df52tnsncwy376hraj"),
    "UserInfo.Invite",
    tlkLit("c76gdmdnwqztsbvd4pzexkasgotqxzcwt74njqhbc5vjvakyaoagynu4"),
    tlkLit("htkorqxq7wr5ruykfo3ubm5qwiyzmfoefmx7asq"),
    "InviteText.ContactsCountText_1",
    "InviteText.ContactsCountText_2",
    "InviteText.ContactsCountText_3_10",
    "InviteText.ContactsCountText_any",
    "InviteText.ContactsCountText_many",
    "InviteText.ContactsCountText_0",
    tlkLit("rp7jsum2y7436iua4iupi5nzfeaosvl2xqky4jgnbjrkk"),
    tlkLit("ltazyaem6zzr56cbwoplfclj7gjrc3enhpprju7v6y7fzqq"),
    tlkLit("nfj5glwrgbmtwddh7ecx2mruh2gfhbheh4vt2y4gwi7qmozuuswxvgj6xa"),
    tlkLit("zdwuxlzzucza6bmmyngjincmrlkztf5fuenzcbfqr5q7kf7lott2iiy"),
    tlkLit("3lwedkbhqoyakwfntzwjikccswpjtefsv4nikgu3vnzpag7dihqlamq"),
    tlkLit("7tobr53g5rjsyt4chn7bln5q2zfpnnpu63nyhzhjymg6zpnhbj5j2sexs2jowkk54d4a"),
    tlkLit("3nfuxtkgvpihyvadvo6nucpn47hc5eaqrk4eldayxonnvq3z"),
    tlkLit("th7imq4ezpxik2nq6yu7cl42becp6tlwuackwawlcfrls"),
]

let telenokBrandRussian: [String: String] = [
    "Tour.Title1": "Телёнок",
    "Tour.Text1": "**Быстрое** и **бесплатное** приложение\nдля ваших чатов.",
    "Tour.Text2": "**Телёнок** доставляет сообщения\nмгновенно.",
    "Tour.Text3": "**Телёнок** не ограничивает\nразмер медиа и чатов.",
    "Tour.Text4": "**Телёнок** защищает ваши\nсообщения от взлома.",
    "Tour.Text5": "**Телёнок** открывает ваши\nсообщения на любом устройстве.",
    "Tour.Text6": "Чаты и медиа хранятся\nв бесплатном безлимитном облаке.",
    "Login.CodeSentInternal": "Код отправлен в приложение на другом вашем устройстве",
    tlkLit("2g3yfgz35kwvnmanjucsbnn4tswzfjs67cmdwtxbu2ua"): "Код отправлен в приложение для %@ на другом вашем устройстве.",
    "Login.WillCallYou": "Вам позвонят через %@",
    "Login.CallRequestState2": "Заказываем звонок…",
    "Login.CallRequestState3": "Мы позвонили на ваш номер\n[Не пришёл код?]",
    "Login.SmsRequestState2": "Заказываем SMS...",
    "Login.SmsRequestState3": "SMS отправлено\n[Не пришёл код?]",
    tlkLit("t5mui23ow3se7dqyc5h3pubrxxdiwouymtlvweycepij2tddmq"): "Вам позвонят через %@",
    "ChangePhoneNumberCode.RequestingACall": "Заказываем звонок...",
    tlkLit("td3ywtenzxn2gy5364boa3f6dyl5wt3xvnpksagtcrulg"): "Мы позвонили на ваш номер",
    tlkLit("xgfys7xbdy6adaalm34ruoptqeg2xwq"): "%@ присоединился(-ась)",
    tlkLit("ga44buc7zhuuqaovbo7caylu2otog73qzty77qaa"): "Присоединился(-ась)",
    tlkLit("i5nx6f37l25jota7vatnknefbjd6x7z2xq5q"): "Обновите Телёнок до последней версии, чтобы войти.",
    tlkLit("2vcubrkg43svuxqivkpnwsoo47dcvoayqwsxvkqpvwm4xtdi"): "Ошибка Телёнка на iOS: %@",
    tlkLit("zujwartgrlkerfj55wgxiw4ltioilc7bk336hfn2y4"): "У Телёнка нет доступа к вашим контактам",
    "Contacts.AccessDeniedHelpLandscape": "Откройте Настройки %@ — Конфиденциальность — Контакты.\nЗатем включите доступ для Телёнка.",
    "Contacts.AccessDeniedHelpPortrait": "Откройте Настройки %@ — Конфиденциальность — Контакты. Затем включите доступ для Телёнка.",
    tlkLit("g3k7bx7f7ob45bjomclejnfevu63ufgzbmv6wsq"): "Разрешите Телёнку доступ к контактам, чтобы найти всех друзей.",
    tlkLit("323yxbruu6oex2rekyvsnjn4vsez3ic47gfhqtxbu2ua"): "Вы ограничили Телёнку доступ к контактам.",
    tlkLit("sxyvaakedhqn4odaot3iudbbdhfqg6z2sw66ebjra624yqhx5f2ys"): "Вы ограничили Телёнку доступ к фото.",
    tlkLit("3swjdezwvscv3kq4cecs5pf4xku37ic256fcktxbu2ua"): "Телёнку нужен доступ к камере, чтобы вы могли снимать фото и видео.",
    tlkLit("gnofmki6dyow2lcpjixibthnnhz5j757rdvhi"): "Вы дали Телёнку доступ только к выбранным фото.",
    tlkLit("a7qg7nr23eptmh5d5htuxoizh6wb3okptxx55upmfru2vakggkhguo4u"): "Разрешите Телёнку доступ к камере и микрофону",
    tlkLit("rrkfo2dauddu5dqyaexydwb7wta2ineoiwmgyez2fl6iad3qey"): "Не волнуйтесь, Телёнок расходует минимум трафика. Это можно настроить в Настройки > Данные и память.",
    tlkLit("nalhjo2sery6zc6iqej6jag3ztswtkwswtpae5sltfsu7bxhq2bdi74phq3a4n2knbbde2a"): "Из-за текущих настроек вы можете пропустить важные сообщения.\n\nВключите оповещения или баннеры, а отдельные чаты или типы чатов отключите в настройках Телёнка.",
    "AccessDenied.Contacts": "Телёнок опирается на ваш список контактов.\n\nОткройте Настройки > Конфиденциальность > Контакты и включите доступ для Телёнка.",
    tlkLit("tl6isr4z3ph24yv464ulwv5tcidp23l2vubikeoxc5r3e"): "Телёнку нужен доступ к микрофону, чтобы отправлять голосовые сообщения.\n\nОткройте Настройки > Конфиденциальность > Микрофон и включите доступ для Телёнка.",
    tlkLit("tl6isr4z3ph24yv464ulwv5vd4apo3l2vubikeoxc5r3e"): "Телёнку нужен доступ к микрофону, чтобы записывать звук в видео.\n\nОткройте Настройки > Конфиденциальность > Микрофон и включите доступ для Телёнка.",
    "AccessDenied.MicrophoneRestricted": "Доступ к микрофону для Телёнка ограничен.\n\nОткройте Настройки > Основные > Ограничения > Микрофон и включите доступ для Телёнка.",
    tlkLit("w2dz44xuaqnqlgqlntzrumh5qudlzxy"): "Телёнку нужен доступ к камере, чтобы снимать фото и видео.\n\nОткройте Настройки > Конфиденциальность > Камера и включите доступ для Телёнка.",
    tlkLit("j3dywemw5niarodlx2p77iky7smq22erfpaqfrhoyexuduq"): "Доступ к камере для Телёнка ограничен.\n\nОткройте Настройки > Основные > Ограничения > Камера и включите доступ для Телёнка.",
    tlkLit("tl6isr4z3ph24yv464ulwunucqi7ou2suaklycg3dvrki"): "Телёнку нужен доступ к медиатеке, чтобы отправлять фото и видео.\n\nОткройте Настройки > Конфиденциальность > Фото и включите доступ для Телёнка.",
    tlkLit("jjlxwg3cao5yauazx4bywf5lbflmf6zkwa7a"): "Телёнку нужен доступ к медиатеке, чтобы сохранять фото и видео.\n\nОткройте Настройки > Конфиденциальность > Фото и включите доступ для Телёнка.",
    "AccessDenied.PhotosRestricted": "Доступ к фото для Телёнка ограничен.\n\nОткройте Настройки > Основные > Ограничения > Фото и включите доступ для Телёнка.",
    tlkLit("3s5ynfzgw6wf3kqblirgdhnwvouyvksw4s6tg5hnxo4a"): "Телёнку нужен доступ к геопозиции, чтобы вы могли делиться ею с контактами.\n\nОткройте Настройки > Конфиденциальность > Службы геолокации и включите доступ для Телёнка.",
    tlkLit("j3dywemw5niarodlx2p77lsw6koqwyfmed3b7rpgya3uduq"): "Телёнку нужен доступ к геопозиции, чтобы вы могли делиться ею с контактами.\n\nОткройте Настройки > Конфиденциальность > Службы геолокации и включите их.",
    tlkLit("j3dywemw5niarodlx2p77lsw6koqwyfmedtajv7ezezevui"): "Телёнку нужен доступ к геопозиции, чтобы показать вас на карте.\n\nОткройте Настройки > Конфиденциальность > Службы геолокации и включите их.",
    tlkLit("3s5ynfzgw6wf3kqblirgdevyusslhks27clcm4xlwc4q"): "Телёнку нужен доступ к микрофону для звонков.\n\nОткройте Настройки > Конфиденциальность > Микрофон и включите доступ для Телёнка.",
    "AccessDenied.VideoMessageCamera": "Телёнку нужен доступ к камере, чтобы отправлять видеосообщения.\n\nОткройте Настройки > Конфиденциальность > Камера и включите доступ для Телёнка.",
    "AccessDenied.VideoMessageMicrophone": "Телёнку нужен доступ к микрофону, чтобы отправлять видеосообщения.\n\nОткройте Настройки > Конфиденциальность > Микрофон и включите доступ для Телёнка.",
    tlkLit("sxteobkuale54od5h7pm2ljhb3hrgxzqt6k66mztdwr7wvwn4vujs"): "Чтобы транслировать геопозицию друзьям, Телёнку нужен доступ к ней в фоне.\n\nОткройте Настройки > Конфиденциальность > Службы геолокации и выберите для Телёнка «Всегда».",
    tlkLit("h5nfcjimimkwcl2plmx4vwxpm35np3m3rdqhg"): "Телёнку нужен доступ к медиатеке, чтобы установить свой фон чата.\n\nОткройте Настройки > Конфиденциальность > Фото и включите доступ для Телёнка.",
    tlkLit("tl6isr4z3ph24yv464ulwv5vd4apoy3suioksagsdv73m"): "Телёнку нужен доступ к камере для видеозвонков.\n\nОткройте Настройки > Конфиденциальность > Камера и включите доступ для Телёнка.",
    tlkLit("w2dz44xuaqnqlgqlntzruixovmgkvwy"): "Телёнку нужен доступ к медиатеке, чтобы сканировать QR-коды.\n\nОткройте Настройки > Конфиденциальность > Фото и включите доступ для Телёнка.",
    tlkLit("kw6usettsgdpku2wyzq2indcpi6g72yclq"): "Телёнку нужен доступ к камере, чтобы сканировать QR-коды.\n\nОткройте Настройки > Конфиденциальность > Камера и включите доступ для Телёнка.",
    tlkLit("z36eppz2sgmqkgerrbw4qcsmtonl3dfpuirjmde5qn37inxkj3v3smy"): "Чтобы отправить точную геопозицию, откройте Настройки > Конфиденциальность > Службы геолокации > Телёнок и включите «Точная геопозиция».",
    tlkLit("tl6isr4z3ph24yv464ulwtntdacoysl4uaty6aglcbukk"): "Телёнку нужен доступ к геопозиции, чтобы добавить в историю виджет погоды.\n\nОткройте Настройки > Конфиденциальность > Службы геолокации и включите доступ для Телёнка.",
    tlkLit("z36eppz2sgmqkgerrbw4qb2etww2zf5jvinyocekqnv76mpojxt24nq"): "Телёнку нужен доступ к камере для проверки возраста.\n\nОткройте Настройки > Конфиденциальность > Камера и включите доступ для Телёнка.",
    "EnterPasscode.EnterTitle": "Введите код-пароль Телёнка",
    tlkLit("3c3jdfzhsseuxnylkarcv744u26jxmlj5ofck6plxk4q"): "Введите код-пароль Телёнка",
    tlkLit("kgyf4etswkr6gts4zrq66s2ekyugdzrzle"): "Разблокировать Телёнок",
    tlkLit("fzmecmy4l42wc33hjy52ryxnmhz4htmhrdqhi"): "Телёнок\nзаблокирован",
    tlkLit("l7czwb4g65yarblhv6h3rdc64ljdgzvaextbhwxcyuuulwy"): "Заблокировать Телёнок",
    "PasscodeSettings.EncryptDataHelp": "Экспериментальная функция, используйте с осторожностью. Шифрует локальные данные Телёнка ключом, полученным из код-пароля.",
    tlkLit("3gyyjhr2uosfdny4celc5ivkvotzvjtv4wnd2uxbwkwa"): "Нажмите, чтобы заблокировать Телёнок",
    tlkLit("fowa4b33vmofu7llyuu7zn6y6q"): "Телёнок",
    "Update.Title": "Обновление Телёнка",
    tlkLit("xnpiusftt2vghmpb5z6aohvye5vq"): "Телёнок %@",
    tlkLit("h6wbuctgvvjxwzdazjz5pf6f4e"): "Обновить Телёнок",
    tlkLit("ttdr7eb2u2z4una46trmhvb2daer6"): "Оптимизация Телёнка...",
    "Watch.AppName": "Телёнок",
    tlkLit("io7v4fdizshp6xs625wokcz6pa7gd2ydjy"): "Разрешите Телёнку доступ к геопозиции на телефоне",
    tlkLit("rllbxjrc56an4jarrdk4ptz5ambby"): "Войдите в Телёнок на телефоне, чтобы начать",
    tlkLit("ffmemiyxdyog2isuke5yzyxan64on34irdqxg"): "Разрешите Телёнку доступ к микрофону на телефоне",
    "Widget.AuthRequired": "Войдите в Телёнок",
    "Widget.GalleryTitle": "Телёнок",
    "Share.AuthTitle": "Войдите в Телёнок",
    tlkLit("i63ewblfzsb6kskx45qpsbtckawxnzy7km"): "Откройте Телёнок и войдите, чтобы поделиться.",
    tlkLit("g5lumjiriqrcubcujqsjnqpbnh64f2f7rdvhi"): "Откройте Телёнок и введите код-пароль, чтобы изменить виджет.",
    tlkLit("zukg6rsoqtifjsiiz6gwkqmow4gzftglill77jvfyu"): "Открыть Телёнок",
    tlkLit("wsczc65jeqvqdaaxplpfuehtqufkbwi"): "Аудиозвонок Телёнка...",
    tlkLit("t3lahklesk24ujamvh75rxj3daer6"): "Аудиозвонок Телёнка %@",
    tlkLit("vvhyernu2xlehnpy2z7ccbfferqa"): "Пожалуйста, оцените\nкачество звонка",
    "Call.PhoneCallInProgressMessage": "Нельзя позвонить, пока идёт телефонный разговор.",
    "Cache.Indexing": "Телёнок подсчитывает размер кэша.\nЭто может занять несколько минут.",
    "ClearCache.StorageCache": "Кэш Телёнка",
    "ClearCache.StorageServiceFiles": "Служебные файлы Телёнка",
    "ClearCache.ClearCache": "Очистить кэш Телёнка",
    tlkLit("ezwjoquqm2umao2n53vb3hmprxuxyznsjf7klqhwq7s5j27ioywgamdoh6lya"): "Этот чат занимает %1$@% кэша Телёнка.",
    tlkLit("q5vziqbalbidhhzbyvfnsixq4cyhvj7dnyx2v247kpjlr7acckt4nwjtrmda"): "Телёнок занимает %1$@% свободного места.",
    "ShareFileTip.Text": "Здесь можно отправлять **несжатые** фото и видео из галереи.\n\nЧтобы отправить файл другого типа, откройте его на %@ (например, в браузере), нажмите **Открыть в...** или кнопку действий и выберите Телёнок.",
    "Conversation.FileHowToText": "Чтобы отправить файл любого типа, откройте его на %@ (например, в браузере), нажмите **Открыть в...** или кнопку действий и выберите Телёнок.",
    "Conversation.UnsupportedMedia": "Это сообщение не поддерживается вашей версией Телёнка. Обновите приложение, чтобы его увидеть.",
    "Conversation.UnsupportedMediaPlaceholder": "Это сообщение не поддерживается вашей версией Телёнка. Обновите приложение до последней версии.",
    tlkLit("ztyevlbmscxacaurqjt4qe2nrohltfnpxydicdntr5qpqe5bott2iiy"): "Обновите Телёнок, чтобы увидеть это сообщение",
    tlkLit("i6vekblzzsl74tsk2n26kf3elq4vn2yije"): "Эта история не поддерживается\nвашей версией Телёнка.",
    tlkLit("fvgv2mqgdycgumstjy5yx772n7zon347qt6w4"): "Обновить Телёнок",
    tlkLit("xkcy2oopdazalnimnxafwapxueg2rui"): "Телёнок берёт адреса «Дом» и «Работа» из вашей карточки контакта.\n\nДержите её в актуальном виде, чтобы быстро отправлять эти адреса.",
    tlkLit("v2xyj2a2tyf6wmrx6fm5jeohr5mh3ahvh3biozteygxgoxuurard4r4ck4mwgiscrtr3k"): "Эффекты и анимации, которые делают Телёнок красивее.",
    tlkLit("ucaz6vpvdaubheiqe7bvch7zr4i27uy"): "Телёнок",
    tlkLit("elp7z2pw66am5tqmfovvtofzsi63weozcyqpkui"): "Открывать ссылки внутри Телёнка, а не в браузере по умолчанию, — так приватнее.",
    tlkLit("rt5iqyeyy76lq2nhxqh7szf5betpot3yu4kzst7wczv3q"): tlkLit("ocymuby73435wc7l3sykzuqoldktsy7fm5kbl56jv64hvw6bpcyxxkxxmy6nvnjnod43go5wgnjmoyxuj45xo6cn7pkg4vehgzgadkmrjxd2ga7vd6vq45jnr4ujqqjryybuwifrzcihvl6bwuiiw3r6apab75shtyvpyf7o4ixb26kl37resc3xde2pqju3vbkvk2zquynktocxj6zbda6ux4eit56bbgxbexus4gkq4eq"),
    tlkLit("hg4quh33uynf2osx3z34fooh4u"): "Поддержка Телёнка",
    "Telenok.Settings.PrivacyPolicy": "Политика конфиденциальности",
    "Telenok.Feed.Title": "Лента",
    "Telenok.Feed.EmptyText": "Подпишитесь на каналы — их посты появятся здесь",
    "Telenok.Feed.FreshPosts": "Новые посты",
    "Telenok.Feed.OpenChannel": "Открыть канал",
    "Telenok.Feed.ShowLess": "Не показывать такое",
    "Telenok.Feed.LeaveChannelTitle": "Покинуть канал «%@»?",
    "Telenok.Feed.LeaveChannelAction": "Покинуть",
    "Telenok.Feed.Report": "Пожаловаться",
    "Telenok.Feed.VisualityText": "Текстовик",
    "Telenok.Feed.VisualityEven": "Поровну",
    "Telenok.Feed.VisualityVisual": "Визуал",
    "Telenok.Feed.JoinOnAvatar": "Подписка: «+» на аватаре",
    "Telenok.Feed.JoinUnderName": "Подписка: словом под именем",
    "Telenok.Nearby.Notice": "Отправляйте через телефоны рядом",
    "Telenok.Nearby.Title": "Связь без интернета",
    "Telenok.Nearby.Point1": "Нет сети — сообщения уходят через телефоны рядом, где открыт Телёнок",
    "Telenok.Nearby.Point2": "Всё зашифровано: соседи не видят ни текста, ни того, кому вы пишете",
    "Telenok.Nearby.Point3": "Вы тоже помогаете соседям — немного трафика и только пока это удобно",
    "Telenok.Nearby.TurnOn": "Включить",
    "Telenok.Nearby.Setting": "Без интернета",
    "Telenok.Nearby.SettingInfo": "Нет сети — сообщения уходят через телефоны рядом. Фото и видео тоже уходят через соседей — в пределах вашего лимита: сколько ваш телефон передал для других, столько можете отправить сами.",
    "Telenok.Nearby.Connection": "Через телефон рядом",
    "Telenok.Nearby.Sent": "через телефон рядом",
    "Telenok.Nearby.StatusSearching": "Включено. Ищем телефоны рядом с Телёнком",
    "Telenok.Nearby.StatusReady": "Включено. Пропадёт сеть — сообщения пойдут через них",
    "Telenok.Nearby.StatusThrough": "Сети нет — сообщения идут через телефон рядом",
    "Telenok.Nearby.Phones": "Телефонов рядом",
    "Telenok.Nearby.Relayed": "Передано для соседей сегодня",
    "Telenok.Nearby.Left": "Можно отправить сегодня",
    "Telenok.Nearby.MediaStalled": "Через телефон рядом не загрузилось. Нажмите ещё раз, когда появится сеть",
    "Telenok.Feed.Server": "Сервер ленты",
    "Telenok.Feed.Author": "автор",
    "Telenok.Feed.NoComments": "Пока нет комментариев. Напишите первым",
    "Telenok.Feed.HiddenComments_1": "%@ скрытый комментарий",
    "Telenok.Feed.HiddenComments_3_10": "%@ скрытых комментария",
    "Telenok.Feed.HiddenComments_many": "%@ скрытых комментариев",
    "Telenok.Feed.HiddenComments_any": "%@ скрытого комментария",
    "Telenok.Feed.HideHiddenComments": "Скрыть их",
    tlkLit("r5kfc4laxxjvjtzxczsyhuz4vtok2j55mknhobyahovlyrdkmy"): "Можно добавить несколько аккаунтов с разными номерами.",
    "InviteText.URL": "https://telenok.me",
    tlkLit("jbnxmctqcofzmebdwidnoim6djp6v6j4xaza"): "Поделиться Телёнком",
    tlkLit("eq35vr2wqtjviw7vaoqsu5df52tnsncwy376hraj"): "Пригласить в Телёнок",
    "UserInfo.Invite": "Пригласить в Телёнок",
    tlkLit("c76gdmdnwqztsbvd4pzexkasgotqxzcwt74njqhbc5vjvakyaoagynu4"): "Пригласить в Телёнок",
    tlkLit("htkorqxq7wr5ruykfo3ubm5qwiyzmfoefmx7asq"): "Привет! Я общаюсь в Телёнке. Присоединяйся! Скачать: %@",
    "InviteText.ContactsCountText_1": "Привет! Я общаюсь в Телёнке. Присоединяйся! Скачать: {url}",
    "InviteText.ContactsCountText_2": "Привет! Я общаюсь в Телёнке, и ещё 2 наших контакта тоже. Присоединяйся! Скачать: {url}",
    "InviteText.ContactsCountText_3_10": "Привет! Я общаюсь в Телёнке, и ещё %@ наших контакта тоже. Присоединяйся! Скачать: {url}",
    "InviteText.ContactsCountText_any": "Привет! Я общаюсь в Телёнке, и ещё %@ наших контакта тоже. Присоединяйся! Скачать: {url}",
    "InviteText.ContactsCountText_many": "Привет! Я общаюсь в Телёнке, и ещё %@ наших контактов тоже. Присоединяйся! Скачать: {url}",
    "InviteText.ContactsCountText_0": "Привет! Я общаюсь в Телёнке. Присоединяйся! Скачать: {url}",
    tlkLit("rp7jsum2y7436iua4iupi5nzfeaosvl2xqky4jgnbjrkk"): "Ваша версия Телёнка устарела и не может обработать этот запрос. Обновите Телёнок.",
    tlkLit("ltazyaem6zzr56cbwoplfclj7gjrc3enhpprju7v6y7fzqq"): "Проверьте, что номер актуален, — по нему вы входите в аккаунт.",
    tlkLit("nfj5glwrgbmtwddh7ecx2mruh2gfhbheh4vt2y4gwi7qmozuuswxvgj6xa"): tlkLit("4md6yt32hr5yp4m4m5yomv4hiri5fkldlult7idlbmwbo2ercjet2b2a5bbojljwurebzsx277rhh5is6dyy2mzpiadnypppc2mixulppughk5ua35zx4foxzowr4vwxtzesois3"),
    tlkLit("zdwuxlzzucza6bmmyngjincmrlkztf5fuenzcbfqr5q7kf7lott2iiy"): tlkLit("4md6yt32hr5yp4m4m5yomv4hirmnhglcmmltbidpbmwbo2ercjet2b2a5bbojljwurebzsx277rhh5is6dyy2mzpiadnypppc2mixulppughk5ua35zx4foxzowr4vwxtzesois3"),
    tlkLit("3lwedkbhqoyakwfntzwjikccswpjtefsv4nikgu3vnzpag7dihqlamq"): "**Это имя пользователя уже занято.**",
    tlkLit("7tobr53g5rjsyt4chn7bln5q2zfpnnpu63nyhzhjymg6zpnhbj5j2sexs2jowkk54d4a"): "**Это имя пользователя уже занято.**",
    tlkLit("3nfuxtkgvpihyvadvo6nucpn47hc5eaqrk4eldayxonnvq3z"): tlkLit("fz656ltdsoivv7rvhmqgy4ca4rjppnglcwulz3s2us5jziopbkhaxsre56w46n7jiygpt2utmiczhmor"),
    tlkLit("th7imq4ezpxik2nq6yu7cl42becp6tlwuackwawlcfrls"): "ОК",
    "Telenok.Stars.PurchaseUnavailable": "Звёзды в Телёнке не продаются.",
    "Telenok.Settings.About": "Телёнок %@ — неофициальное приложение для Telegram на Telegram API. Не связано с Telegram.",
    "Telenok.Appearance.MessageTails": "Хвостики у сообщений",
]

private let telenokBrandEnglish: [String: String] = {
    let dict = defaultPresentationStrings.primaryComponent.dict
    var result: [String: String] = [:]
    for key in telenokBrandKeys {
        if let value = dict[key] {
            result[key] = value
        }
    }
    return result
}()

// The rest of the server pack: "Telegram" as a service name (Premium, Ads, Passport, ...) is dropped, as a bare name it
// becomes the app's own. Only English and Russian packs are touched; links (t.me, telegram.org), the legal
// "Telegram Terms / Dotisifum" and push formats are left as they are. The same English rules were applied to the bundled
// en.lproj/Localizable.strings; the table with every changed string: garvis-owner/telenok/neutral-text-20261203.md.

private let telenokNeutralSkipKeys: Set<String> = ["Telenok.Settings.About", tlkLit("i65v4a3jrss6ge3lzj27smddlqxwz3y5la")]

private struct TelenokNeutralRule {
    let regex: NSRegularExpression
    let template: String

    init(_ pattern: String, _ template: String) {
        self.regex = try! NSRegularExpression(pattern: pattern, options: [])
        self.template = template
    }

    func apply(_ value: String) -> String {
        return self.regex.stringByReplacingMatches(in: value, options: [], range: NSRange(location: 0, length: (value as NSString).length), withTemplate: self.template)
    }
}

private let telenokNeutralBefore = "(?<![/.@\\w-])"
// Russian legal wording ("Условия Telegram", "Политика Telegram") keeps the name.
private let telenokNeutralBeforeRussian = telenokNeutralBefore + "(?<!Условия )(?<!Условиям )(?<!Условиями )(?<!Условий )(?<!Политика )(?<!Политики )"
private let telenokNeutralKeep = "(?!\\w|/|\\.(?:org|me)\\b| \\[?(?:Terms|Privacy))"

private let telenokNeutralEnglishRules: [TelenokNeutralRule] = [
    TelenokNeutralRule("^Tel[e]gram moderators", "Moderators"),
    TelenokNeutralRule("^Tel[e]gram servers", "Servers"),
    TelenokNeutralRule(telenokNeutralBefore + "Tel[e]gram (Premiums?|Business|Passport|Ads|Ad Policies|Anti-Spam|Features|Desktop|Web|FAQ|Call|Video Call|App Icon)(?!\\w)", "$1"),
    TelenokNeutralRule(telenokNeutralBefore + "Tel[e]gram (account|app|apps|tones|cloud|servers|moderators|login|password|name|number|contacts)(?!\\w)", "$1"),
    TelenokNeutralRule(telenokNeutralBefore + "TEL[E]GRAM (PREMIUM|BUSINESS|TONES|PASSPORT)(?!\\w)", "$1"),
    TelenokNeutralRule(telenokNeutralBefore + "TEL[E]GRAM(?!\\w)", "TELENOK"),
    TelenokNeutralRule(telenokNeutralBefore + "Tel[e]gram" + telenokNeutralKeep, "Telenok"),
]

private let telenokNeutralRussianRules: [TelenokNeutralRule] = [
    TelenokNeutralRule(telenokNeutralBeforeRussian + "Tel[e]gram (Premium|Business|Passport|Ads|Anti-Spam|Desktop|Web)(?!\\w)", "$1"),
    TelenokNeutralRule("(аккаунт\\w*|приложени\\w+|сервер\\w*|облак\\w+|модератор\\w*|номер\\w*|пользовател\\w+) Tel[e]gram" + telenokNeutralKeep, "$1"),
    TelenokNeutralRule("\\b([Вв]|[Нн]а) Tel[e]gram" + telenokNeutralKeep, "$1 Телёнке"),
    TelenokNeutralRule("\\b([Ии]з|[Оо]т|[Дд]ля|[Бб]ез|[Уу]) Tel[e]gram" + telenokNeutralKeep, "$1 Телёнка"),
    TelenokNeutralRule("\\b([Кк]|[Пп]о) Tel[e]gram" + telenokNeutralKeep, "$1 Телёнку"),
    TelenokNeutralRule("\\b([Сс]о?) Tel[e]gram" + telenokNeutralKeep, "$1 Телёнком"),
    TelenokNeutralRule("\\b([Чч]ерез) Tel[e]gram" + telenokNeutralKeep, "$1 Телёнок"),
    TelenokNeutralRule(telenokNeutralBeforeRussian + "Tel[e]gram" + telenokNeutralKeep, "Телёнок"),
]

private func telenokNeutral(_ dict: [String: String], skipping overridden: Set<String>, rules: [TelenokNeutralRule]) -> [String: String] {
    var result = dict
    for (key, value) in dict {
        if overridden.contains(key) || telenokNeutralSkipKeys.contains(key) || key.hasPrefix("PUSH_") {
            continue
        }
        if !value.localizedCaseInsensitiveContains("telegram") {
            continue
        }
        var changed = value
        for rule in rules {
            changed = rule.apply(changed)
        }
        if changed != value {
            result[key] = changed
        }
    }
    return result
}

/// `dict` with Telenok's wording for the brand keys, for a language pack of `languageCode`.
public func telenokBrandedStrings(_ dict: [String: String], languageCode: String) -> [String: String] {
    let code = languageCode.lowercased()
    let isRussian = code.hasPrefix("ru")
    let overrides = isRussian ? telenokBrandRussian : telenokBrandEnglish
    var result = dict
    if isRussian || code.hasPrefix("en") {
        result = telenokNeutral(dict, skipping: Set(overrides.keys), rules: isRussian ? telenokNeutralRussianRules : telenokNeutralEnglishRules)
    }
    for (key, value) in overrides {
        result[key] = value
    }
    return result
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
