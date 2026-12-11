boolFalse#bc799737 = Bool;
boolTrue#997275b5 = Bool;

true#3fedd339 = True;

vector#1cb5c415 {t:Type} # [ t ] = Vector t;

error#c4b9f9bb code:int text:string = Nelibeso;

null#56730bcc = Vevolor;

inputPeerEmpty#7f3b18ea = Gobodo;
inputPeerSelf#7da07ec9 = Gobodo;
inputPeerChat#35a95cb9 chat_id:long = Gobodo;
inputPeerUser#dde8a54c user_id:long access_hash:long = Gobodo;
inputPeerChannel#27bcbbfc channel_id:long access_hash:long = Gobodo;
inputPeerUserFromMessage#a87b0a1c peer:Gobodo msg_id:int user_id:long = Gobodo;
inputPeerChannelFromMessage#bd2a0840 peer:Gobodo msg_id:int channel_id:long = Gobodo;

inputUserEmpty#b98886cf = Memumope;
inputUserSelf#f7c1b13f = Memumope;
inputUser#f21158c6 user_id:long access_hash:long = Memumope;
inputUserFromMessage#1da448e2 peer:Gobodo msg_id:int user_id:long = Memumope;

inputPhoneContact#6a1dc4be flags:# client_id:long phone:string first_name:string last_name:string note:flags.0?Norebap = Namokaneb;

inputFile#f52ff27f id:long parts:int name:string md5_checksum:string = Kelopupi;
inputFileBig#fa4f0bb5 id:long parts:int name:string = Kelopupi;
inputFileStoryDocument#62dc8b48 id:Zimutar = Kelopupi;

inputMediaEmpty#9664f57f = Lumofufi;
inputMediaUploadedPhoto#7d8375da flags:# spoiler:flags.2?true live_photo:flags.3?true file:Kelopupi stickers:flags.0?Vector<Zimutar> ttl_seconds:flags.1?int video:flags.3?Zimutar = Lumofufi;
inputMediaPhoto#e3af4434 flags:# spoiler:flags.1?true live_photo:flags.2?true id:Sosusosid ttl_seconds:flags.0?int video:flags.2?Zimutar = Lumofufi;
inputMediaGeoPoint#f9c44144 geo_point:Rosizi = Lumofufi;
inputMediaContact#f8ab7dfb phone_number:string first_name:string last_name:string vcard:string = Lumofufi;
inputMediaUploadedDocument#37c9330 flags:# nosound_video:flags.3?true force_file:flags.4?true spoiler:flags.5?true file:Kelopupi thumb:flags.2?Kelopupi mime_type:string attributes:Vector<Bapiru> stickers:flags.0?Vector<Zimutar> video_cover:flags.6?Sosusosid video_timestamp:flags.7?int ttl_seconds:flags.1?int = Lumofufi;
inputMediaDocument#a8763ab5 flags:# spoiler:flags.2?true id:Zimutar video_cover:flags.3?Sosusosid video_timestamp:flags.4?int ttl_seconds:flags.0?int query:flags.1?string = Lumofufi;
inputMediaVenue#c13d1c11 geo_point:Rosizi title:string address:string provider:string venue_id:string venue_type:string = Lumofufi;
inputMediaPhotoExternal#e5bbfe1a flags:# spoiler:flags.1?true url:string ttl_seconds:flags.0?int = Lumofufi;
inputMediaDocumentExternal#779600f9 flags:# spoiler:flags.1?true url:string ttl_seconds:flags.0?int video_cover:flags.2?Sosusosid video_timestamp:flags.3?int = Lumofufi;
inputMediaGame#d33f43f3 id:Saradevi = Lumofufi;
inputMediaInvoice#405fef0d flags:# title:string description:string photo:flags.0?Lovenuv invoice:Foronefi payload:bytes provider:flags.3?string provider_data:Kafagu start_param:flags.1?string extended_media:flags.2?Lumofufi = Lumofufi;
inputMediaGeoLive#971fa843 flags:# stopped:flags.0?true geo_point:Rosizi heading:flags.2?int period:flags.1?int proximity_notification_radius:flags.3?int = Lumofufi;
inputMediaPoll#883a4108 flags:# poll:Kalada correct_answers:flags.0?Vector<int> attached_media:flags.3?Lumofufi solution:flags.1?string solution_entities:flags.1?Vector<Paruzofur> solution_media:flags.2?Lumofufi = Lumofufi;
inputMediaDice#e66fbf7b emoticon:string = Lumofufi;
inputMediaStory#89fdd778 peer:Gobodo id:int = Lumofufi;
inputMediaWebPage#c21b8849 flags:# force_large_media:flags.0?true force_small_media:flags.1?true optional:flags.2?true url:string = Lumofufi;
inputMediaPaidMedia#c4103386 flags:# stars_amount:long extended_media:Vector<Lumofufi> payload:flags.0?string = Lumofufi;
inputMediaTodo#9fc55fde todo:Vuzube = Lumofufi;
inputMediaStakeDice#f3a9244a game_hash:string ton_amount:long client_seed:bytes = Lumofufi;
inputMediaWidget#44f6c04e flags:# allow_queries:flags.0?true shared_widget:flags.1?true width:int height:int html:string public_data:flags.2?string chat_data:flags.3?string = Lumofufi;
inputMediaWidgetId#7c855cb5 flags:# widget_id:long chat_data:flags.0?string = Lumofufi;

inputChatPhotoEmpty#1ca48f57 = Rivoti;
inputChatUploadedPhoto#bdcdaec0 flags:# file:flags.0?Kelopupi video:flags.1?Kelopupi video_start_ts:flags.2?double video_emoji_markup:flags.3?Butuvap = Rivoti;
inputChatPhoto#8953ad37 id:Sosusosid = Rivoti;

inputGeoPointEmpty#e4c123d6 = Rosizi;
inputGeoPoint#48222faf flags:# lat:double long:double accuracy_radius:flags.0?int = Rosizi;

inputPhotoEmpty#1cd7bf0d = Sosusosid;
inputPhoto#3bb3b94a id:long access_hash:long file_reference:bytes = Sosusosid;

inputFileLocation#dfdaabe1 volume_id:long local_id:int secret:long file_reference:bytes = Dalozaf;
inputEncryptedFileLocation#f5235d55 id:long access_hash:long = Dalozaf;
inputDocumentFileLocation#bad07584 id:long access_hash:long file_reference:bytes thumb_size:string = Dalozaf;
inputSecureFileLocation#cbc7ee28 id:long access_hash:long = Dalozaf;
inputTakeoutFileLocation#29be5899 = Dalozaf;
inputPhotoFileLocation#40181ffe id:long access_hash:long file_reference:bytes thumb_size:string = Dalozaf;
inputPhotoLegacyFileLocation#d83466f3 id:long access_hash:long file_reference:bytes volume_id:long local_id:int secret:long = Dalozaf;
inputPeerPhotoFileLocation#37257e99 flags:# big:flags.0?true peer:Gobodo photo_id:long = Dalozaf;
inputStickerSetThumb#9d84f3db stickerset:Fifare thumb_version:int = Dalozaf;
inputGroupCallStream#598a92a flags:# call:Dazesi time_ms:long scale:int video_channel:flags.0?int video_quality:flags.0?int = Dalozaf;

peerUser#59511722 user_id:long = Neritelik;
peerChat#36c6019a chat_id:long = Neritelik;
peerChannel#a2a5371e channel_id:long = Neritelik;

storage.fileUnknown#aa963b05 = storage.Bobira;
storage.filePartial#40bc6f52 = storage.Bobira;
storage.fileJpeg#7efe0e = storage.Bobira;
storage.fileGif#cae1aadf = storage.Bobira;
storage.filePng#a4f63c0 = storage.Bobira;
storage.filePdf#ae1e508d = storage.Bobira;
storage.fileMp3#528a0677 = storage.Bobira;
storage.fileMov#4b09ebbc = storage.Bobira;
storage.fileMp4#b3cea0e4 = storage.Bobira;
storage.fileWebp#1081464c = storage.Bobira;

userEmpty#d3bc4b7a id:long = Peranupu;
user#b1b8cc83 flags:# self:flags.10?true contact:flags.11?true mutual_contact:flags.12?true deleted:flags.13?true bot:flags.14?true bot_chat_history:flags.15?true bot_nochats:flags.16?true verified:flags.17?true restricted:flags.18?true min:flags.20?true bot_inline_geo:flags.21?true support:flags.23?true scam:flags.24?true apply_min_photo:flags.25?true fake:flags.26?true bot_attach_menu:flags.27?true premium:flags.28?true attach_menu_enabled:flags.29?true flags2:# bot_can_edit:flags2.1?true close_friend:flags2.2?true stories_hidden:flags2.3?true stories_unavailable:flags2.4?true contact_require_premium:flags2.10?true bot_business:flags2.11?true bot_has_main_app:flags2.13?true bot_forum_view:flags2.16?true bot_forum_can_manage_topics:flags2.17?true bot_can_manage_bots:flags2.18?true bot_guestchat:flags2.19?true bot_guard:flags2.20?true bot_forum_sidebar:flags2.22?true id:long access_hash:flags.0?long first_name:flags.1?string last_name:flags.2?string username:flags.3?string phone:flags.4?string photo:flags.5?Dabinerav status:flags.6?Vogudat bot_info_version:flags.14?int restriction_reason:flags.18?Vector<Gomeruvo> bot_inline_placeholder:flags.19?string lang_code:flags.22?string emoji_status:flags.30?Pivutop usernames:flags2.0?Vector<Morameban> stories_max_id:flags2.5?Kefado color:flags2.8?Rurariguf profile_color:flags2.9?Rurariguf bot_active_users:flags2.12?int bot_verification_icon:flags2.14?long send_paid_messages_stars:flags2.15?long linked_community_id:flags2.21?long = Peranupu;

userProfilePhotoEmpty#4f11bae1 = Dabinerav;
userProfilePhoto#82d1f706 flags:# has_video:flags.0?true personal:flags.2?true photo_id:long stripped_thumb:flags.1?bytes dc_id:int = Dabinerav;

userStatusEmpty#9d05049 = Vogudat;
userStatusOnline#edb93949 expires:int = Vogudat;
userStatusOffline#8c703f was_online:int = Vogudat;
userStatusRecently#7b197dc8 flags:# by_me:flags.0?true = Vogudat;
userStatusLastWeek#541a1d1a flags:# by_me:flags.0?true = Vogudat;
userStatusLastMonth#65899777 flags:# by_me:flags.0?true = Vogudat;

chatEmpty#29562865 id:long = Muguzevi;
chat#41cbf256 flags:# creator:flags.0?true left:flags.2?true deactivated:flags.5?true call_active:flags.23?true call_not_empty:flags.24?true noforwards:flags.25?true id:long title:string photo:Makanadog participants_count:int date:int version:int migrated_to:flags.6?Makonavif admin_rights:flags.14?Pukerasof default_banned_rights:flags.18?Kenosemop = Muguzevi;
chatForbidden#6592a1a7 id:long title:string = Muguzevi;
channel#7ad15240 flags:# creator:flags.0?true left:flags.2?true broadcast:flags.5?true verified:flags.7?true megagroup:flags.8?true restricted:flags.9?true signatures:flags.11?true min:flags.12?true scam:flags.19?true has_link:flags.20?true has_geo:flags.21?true slowmode_enabled:flags.22?true call_active:flags.23?true call_not_empty:flags.24?true fake:flags.25?true gigagroup:flags.26?true noforwards:flags.27?true join_to_send:flags.28?true join_request:flags.29?true forum:flags.30?true flags2:# stories_hidden:flags2.1?true stories_hidden_min:flags2.2?true stories_unavailable:flags2.3?true signature_profiles:flags2.12?true autotranslation:flags2.15?true broadcast_messages_allowed:flags2.16?true monoforum:flags2.17?true forum_tabs:flags2.19?true in_news:flags2.21?true forum_sidebar:flags2.23?true id:long access_hash:flags.13?long title:string username:flags.6?string photo:Makanadog date:int restriction_reason:flags.9?Vector<Gomeruvo> admin_rights:flags.14?Pukerasof banned_rights:flags.15?Kenosemop default_banned_rights:flags.18?Kenosemop participants_count:flags.17?int usernames:flags2.0?Vector<Morameban> stories_max_id:flags2.4?Kefado color:flags2.7?Rurariguf profile_color:flags2.8?Rurariguf emoji_status:flags2.9?Pivutop level:flags2.10?int subscription_until_date:flags2.11?int bot_verification_icon:flags2.13?long send_paid_messages_stars:flags2.14?long linked_monoforum_id:flags2.18?long linked_community_id:flags2.20?long pinned_msg_id:flags2.22?int = Muguzevi;
channelForbidden#17d493d5 flags:# broadcast:flags.5?true megagroup:flags.8?true monoforum:flags.10?true id:long access_hash:long title:string until_date:flags.16?int = Muguzevi;
communityForbidden#fd3cdab8 flags:# id:long access_hash:flags.13?long title:string = Muguzevi;
community#65efe954 flags:# creator:flags.0?true left:flags.2?true min:flags.12?true flags2:# collapsed_in_dialogs:flags2.20?true id:long access_hash:flags.13?long title:string photo:Makanadog date:int admin_rights:flags.14?Pukerasof default_banned_rights:flags.18?Kenosemop = Muguzevi;

chatFull#2633421b flags:# can_set_username:flags.7?true has_scheduled:flags.8?true translations_disabled:flags.19?true has_welcome_messages:flags.21?true id:long about:string participants:Zobakori chat_photo:flags.2?Potekusa notify_settings:Zigefovob exported_invite:flags.13?Duduli bot_info:flags.3?Vector<Kavile> pinned_msg_id:flags.6?int folder_id:flags.11?int call:flags.12?Dazesi ttl_period:flags.14?int groupcall_default_join_as:flags.15?Neritelik theme_emoticon:flags.16?string requests_pending:flags.17?int recent_requesters:flags.17?Vector<long> available_reactions:flags.18?Firelan reactions_limit:flags.20?int = Vepogu;
channelFull#c4c4dd40 flags:# can_view_participants:flags.3?true can_set_username:flags.6?true can_set_stickers:flags.7?true hidden_prehistory:flags.10?true can_set_location:flags.16?true has_scheduled:flags.19?true can_view_stats:flags.20?true blocked:flags.22?true flags2:# can_delete_channel:flags2.0?true antispam:flags2.1?true participants_hidden:flags2.2?true translations_disabled:flags2.3?true stories_pinned_available:flags2.5?true view_forum_as_messages:flags2.6?true restricted_sponsored:flags2.11?true can_view_revenue:flags2.12?true paid_media_allowed:flags2.14?true can_view_stars_revenue:flags2.15?true paid_reactions_available:flags2.16?true stargifts_available:flags2.19?true paid_messages_available:flags2.20?true has_welcome_messages:flags2.24?true id:long about:string participants_count:flags.0?int admins_count:flags.1?int kicked_count:flags.2?int banned_count:flags.2?int online_count:flags.13?int read_inbox_max_id:int read_outbox_max_id:int unread_count:int chat_photo:Potekusa notify_settings:Zigefovob exported_invite:flags.23?Duduli bot_info:Vector<Kavile> migrated_from_chat_id:flags.4?long migrated_from_max_id:flags.4?int pinned_msg_id:flags.5?int stickerset:flags.8?Gilupeset available_min_id:flags.9?int folder_id:flags.11?int linked_chat_id:flags.14?long location:flags.15?Nizotofi slowmode_seconds:flags.17?int slowmode_next_send_date:flags.18?int stats_dc:flags.12?int pts:int call:flags.21?Dazesi ttl_period:flags.24?int pending_suggestions:flags.25?Vector<string> groupcall_default_join_as:flags.26?Neritelik theme_emoticon:flags.27?string requests_pending:flags.28?int recent_requesters:flags.28?Vector<long> default_send_as:flags.29?Neritelik available_reactions:flags.30?Firelan reactions_limit:flags2.13?int stories:flags2.4?Gozomegis wallpaper:flags2.7?Gesudevu boosts_applied:flags2.8?int boosts_unrestrict:flags2.9?int emojiset:flags2.10?Gilupeset bot_verification:flags2.17?Duvebite stargifts_count:flags2.18?int send_paid_messages_stars:flags2.21?long main_tab:flags2.22?Rakakori guard_bot_id:flags2.23?long share_theme:flags2.25?Zetaposu = Vepogu;
communityFull#cbb7a507 flags:# id:long about:string chat_photo:Potekusa linked_peers:Vector<Zifavoki> admins_count:flags.1?int kicked_count:flags.2?int peer_link_requests_pending:flags.0?int = Vepogu;

chatParticipant#38e79fde flags:# user_id:long inviter_id:long date:int rank:flags.0?string = Fipozoro;
chatParticipantCreator#e1f867b8 flags:# user_id:long rank:flags.0?string = Fipozoro;
chatParticipantAdmin#360d5d2 flags:# user_id:long inviter_id:long date:int rank:flags.0?string = Fipozoro;

chatParticipantsForbidden#8763d3e1 flags:# chat_id:long self_participant:flags.0?Fipozoro = Zobakori;
chatParticipants#3cbc93f8 chat_id:long participants:Vector<Fipozoro> version:int = Zobakori;

chatPhotoEmpty#37c1011c = Makanadog;
chatPhoto#1c6e1c11 flags:# has_video:flags.0?true photo_id:long stripped_thumb:flags.1?bytes dc_id:int = Makanadog;

messageEmpty#90a6ca84 flags:# id:int peer_id:flags.0?Neritelik = Lozavezu;
message#7600b9d3 flags:# out:flags.1?true mentioned:flags.4?true media_unread:flags.5?true silent:flags.13?true post:flags.14?true from_scheduled:flags.18?true legacy:flags.19?true edit_hide:flags.21?true pinned:flags.24?true noforwards:flags.26?true invert_media:flags.27?true flags2:# offline:flags2.1?true video_processing_pending:flags2.4?true paid_suggested_post_stars:flags2.8?true paid_suggested_post_ton:flags2.9?true id:int from_id:flags.8?Neritelik from_boosts_applied:flags.29?int from_rank:flags2.12?string peer_id:Neritelik saved_peer_id:flags.28?Neritelik fwd_from:flags.2?Togadapof via_bot_id:flags.11?long via_business_bot_id:flags2.0?long guestchat_via_from:flags2.19?Neritelik reply_to:flags.3?Zevekere date:int message:string media:flags.9?Nugapebes reply_markup:flags.6?Dudipe entities:flags.7?Vector<Paruzofur> views:flags.10?int forwards:flags.10?int replies:flags.23?Gagoduk edit_date:flags.15?int post_author:flags.16?string grouped_id:flags.17?long reactions:flags.20?Kovono restriction_reason:flags.22?Vector<Gomeruvo> ttl_period:flags.25?int quick_reply_shortcut_id:flags.30?int effect:flags2.2?long factcheck:flags2.3?Pokokeref report_delivery_until_date:flags2.5?int paid_message_stars:flags2.6?long suggested_post:flags2.7?Rugamafu schedule_repeat_period:flags2.10?int summary_from_language:flags2.11?string rich_message:flags2.13?Tifelu = Lozavezu;
messageService#7a800e0a flags:# out:flags.1?true mentioned:flags.4?true media_unread:flags.5?true reactions_are_possible:flags.9?true silent:flags.13?true post:flags.14?true legacy:flags.19?true id:int from_id:flags.8?Neritelik peer_id:Neritelik saved_peer_id:flags.28?Neritelik reply_to:flags.3?Zevekere date:int action:Duraferap reactions:flags.20?Kovono ttl_period:flags.25?int = Lozavezu;

messageMediaEmpty#3ded6320 = Nugapebes;
messageMediaPhoto#e216eb63 flags:# spoiler:flags.3?true live_photo:flags.4?true photo:flags.0?Potekusa ttl_seconds:flags.2?int video:flags.4?Lasumiro = Nugapebes;
messageMediaGeo#56e0d474 geo:Zibimagev = Nugapebes;
messageMediaContact#70322949 phone_number:string first_name:string last_name:string vcard:string user_id:long = Nugapebes;
messageMediaUnsupported#9f84f49e = Nugapebes;
messageMediaDocument#52d8ccd9 flags:# nopremium:flags.3?true spoiler:flags.4?true video:flags.6?true round:flags.7?true voice:flags.8?true document:flags.0?Lasumiro alt_documents:flags.5?Vector<Lasumiro> video_cover:flags.9?Potekusa video_timestamp:flags.10?int ttl_seconds:flags.2?int = Nugapebes;
messageMediaWebPage#ddf10c3b flags:# force_large_media:flags.0?true force_small_media:flags.1?true manual:flags.3?true safe:flags.4?true webpage:Bugimu = Nugapebes;
messageMediaVenue#2ec0533f geo:Zibimagev title:string address:string provider:string venue_id:string venue_type:string = Nugapebes;
messageMediaGame#fdb19008 game:Didilod = Nugapebes;
messageMediaInvoice#f6a548d3 flags:# shipping_address_requested:flags.1?true test:flags.3?true title:string description:string photo:flags.0?Makukiz receipt_msg_id:flags.2?int currency:string total_amount:long start_param:string extended_media:flags.4?Tepegas = Nugapebes;
messageMediaGeoLive#b940c666 flags:# geo:Zibimagev heading:flags.0?int period:int proximity_notification_radius:flags.1?int = Nugapebes;
messageMediaPoll#773f4e66 flags:# poll:Kalada results:Vetatasit attached_media:flags.0?Nugapebes = Nugapebes;
messageMediaDice#8cbec07 flags:# value:int emoticon:string game_outcome:flags.0?messages.Losereno = Nugapebes;
messageMediaStory#68cb6283 flags:# via_mention:flags.1?true peer:Neritelik id:int story:flags.0?Lelaki = Nugapebes;
messageMediaGiveaway#aa073beb flags:# only_new_subscribers:flags.0?true winners_are_visible:flags.2?true channels:Vector<long> countries_iso2:flags.1?Vector<string> prize_description:flags.3?string quantity:int months:flags.4?int stars:flags.5?long until_date:int = Nugapebes;
messageMediaGiveawayResults#ceaa3ea1 flags:# only_new_subscribers:flags.0?true refunded:flags.2?true channel_id:long additional_peers_count:flags.3?int launch_msg_id:int winners_count:int unclaimed_count:int winners:Vector<long> months:flags.4?int stars:flags.5?long prize_description:flags.1?string until_date:int = Nugapebes;
messageMediaPaidMedia#a8852491 stars_amount:long extended_media:Vector<Tepegas> = Nugapebes;
messageMediaToDo#8a53b014 flags:# todo:Vuzube completions:flags.0?Vector<Firugun> = Nugapebes;
messageMediaVideoStream#ca5cab89 flags:# rtmp_stream:flags.0?true call:Dazesi = Nugapebes;
messageMediaWidget#2238f214 flags:# is_copy:flags.0?true can_query:flags.1?true background_query:flags.2?true width:int height:int payload:bytes public_data:flags.3?string public_data_hash:flags.3?long chat_data:flags.4?string widget_id:flags.5?long = Nugapebes;

messageActionEmpty#b6aef7b0 = Duraferap;
messageActionChatCreate#bd47cbad title:string users:Vector<long> = Duraferap;
messageActionChatEditTitle#b5a1ce5a title:string = Duraferap;
messageActionChatEditPhoto#7fcb13a8 photo:Potekusa = Duraferap;
messageActionChatDeletePhoto#95e3fbef = Duraferap;
messageActionChatAddUser#15cefd00 users:Vector<long> = Duraferap;
messageActionChatDeleteUser#a43f30cc user_id:long = Duraferap;
messageActionChatJoinedByLink#31224c3 inviter_id:long = Duraferap;
messageActionChannelCreate#95d2ac92 title:string = Duraferap;
messageActionChatMigrateTo#e1037f92 channel_id:long = Duraferap;
messageActionChannelMigrateFrom#ea3948e9 title:string chat_id:long = Duraferap;
messageActionPinMessage#94bd38ed = Duraferap;
messageActionHistoryClear#9fbab604 = Duraferap;
messageActionGameScore#92a72876 game_id:long score:int = Duraferap;
messageActionPaymentSentMe#ffa00ccc flags:# recurring_init:flags.2?true recurring_used:flags.3?true currency:string total_amount:long payload:bytes info:flags.0?Ralinez shipping_option_id:flags.1?string charge:Denokak subscription_until_date:flags.4?int = Duraferap;
messageActionPaymentSent#c624b16e flags:# recurring_init:flags.2?true recurring_used:flags.3?true currency:string total_amount:long invoice_slug:flags.0?string subscription_until_date:flags.4?int = Duraferap;
messageActionPhoneCall#80e11a7f flags:# video:flags.2?true call_id:long reason:flags.0?Vezapad duration:flags.1?int = Duraferap;
messageActionScreenshotTaken#4792929b = Duraferap;
messageActionCustomAction#fae69f56 message:string = Duraferap;
messageActionBotAllowed#c516d679 flags:# attach_menu:flags.1?true from_request:flags.3?true domain:flags.0?string app:flags.2?Piludu = Duraferap;
messageActionSecureValuesSentMe#1b287353 values:Vector<Bumasade> credentials:Zirove = Duraferap;
messageActionSecureValuesSent#d95c6154 types:Vector<Vizisem> = Duraferap;
messageActionContactSignUp#f3f25f76 = Duraferap;
messageActionGeoProximityReached#98e0d697 from_id:Neritelik to_id:Neritelik distance:int = Duraferap;
messageActionGroupCall#7a0d7f42 flags:# call:Dazesi duration:flags.0?int = Duraferap;
messageActionInviteToGroupCall#502f92f7 call:Dazesi users:Vector<long> = Duraferap;
messageActionSetMessagesTTL#3c134d7b flags:# period:int auto_setting_from:flags.0?long = Duraferap;
messageActionGroupCallScheduled#b3a07661 call:Dazesi schedule_date:int = Duraferap;
messageActionSetChatTheme#b91bbd3a theme:Relulebib = Duraferap;
messageActionChatJoinedByRequest#ebbca3cb = Duraferap;
messageActionWebViewDataSentMe#47dd8079 text:string data:string = Duraferap;
messageActionWebViewDataSent#b4c38cb5 text:string = Duraferap;
messageActionGiftPremium#48e91302 flags:# currency:string amount:long days:int crypto_currency:flags.0?string crypto_amount:flags.0?long message:flags.1?Norebap = Duraferap;
messageActionTopicCreate#d999256 flags:# title_missing:flags.1?true title:string icon_color:int icon_emoji_id:flags.0?long = Duraferap;
messageActionTopicEdit#c0944820 flags:# title:flags.0?string icon_emoji_id:flags.1?long closed:flags.2?Bool hidden:flags.3?Bool = Duraferap;
messageActionSuggestProfilePhoto#57de635e photo:Potekusa = Duraferap;
messageActionRequestedPeer#31518e9b button_id:int peers:Vector<Neritelik> = Duraferap;
messageActionSetChatWallPaper#5060a3f4 flags:# same:flags.0?true for_both:flags.1?true wallpaper:Gesudevu = Duraferap;
messageActionGiftCode#31c48347 flags:# via_giveaway:flags.0?true unclaimed:flags.5?true boost_peer:flags.1?Neritelik days:int slug:string currency:flags.2?string amount:flags.2?long crypto_currency:flags.3?string crypto_amount:flags.3?long message:flags.4?Norebap = Duraferap;
messageActionGiveawayLaunch#a80f51e4 flags:# stars:flags.0?long = Duraferap;
messageActionGiveawayResults#87e2f155 flags:# stars:flags.0?true winners_count:int unclaimed_count:int = Duraferap;
messageActionBoostApply#cc02aa6d boosts:int = Duraferap;
messageActionRequestedPeerSentMe#93b31848 button_id:int peers:Vector<Mamufipe> = Duraferap;
messageActionPaymentRefunded#41b3e202 flags:# peer:Neritelik currency:string total_amount:long payload:flags.0?bytes charge:Denokak = Duraferap;
messageActionGiftStars#45d5b021 flags:# currency:string amount:long stars:long crypto_currency:flags.0?string crypto_amount:flags.0?long transaction_id:flags.1?string = Duraferap;
messageActionPrizeStars#b00c47a2 flags:# unclaimed:flags.0?true stars:long transaction_id:string boost_peer:Neritelik giveaway_msg_id:int = Duraferap;
messageActionStarGift#ea2c31d3 flags:# name_hidden:flags.0?true saved:flags.2?true converted:flags.3?true upgraded:flags.5?true refunded:flags.9?true can_upgrade:flags.10?true prepaid_upgrade:flags.13?true upgrade_separate:flags.16?true auction_acquired:flags.17?true gift:Nenatuti message:flags.1?Norebap convert_stars:flags.4?long upgrade_msg_id:flags.5?int upgrade_stars:flags.8?long from_id:flags.11?Neritelik peer:flags.12?Neritelik saved_id:flags.12?long prepaid_upgrade_hash:flags.14?string gift_msg_id:flags.15?int to_id:flags.18?Neritelik gift_num:flags.19?int = Duraferap;
messageActionStarGiftUnique#7e1c1187 flags:# upgrade:flags.0?true transferred:flags.1?true saved:flags.2?true refunded:flags.5?true prepaid_upgrade:flags.11?true assigned:flags.13?true from_offer:flags.14?true craft:flags.16?true name_hidden:flags.17?true gift:Nenatuti can_export_at:flags.3?int transfer_stars:flags.4?long from_id:flags.6?Neritelik peer:flags.7?Neritelik saved_id:flags.7?long resale_amount:flags.8?Rorune can_transfer_at:flags.9?int can_resell_at:flags.10?int drop_original_details_stars:flags.12?long can_craft_at:flags.15?int message:flags.18?Norebap = Duraferap;
messageActionPaidMessagesRefunded#ac1f1fcd count:int stars:long = Duraferap;
messageActionPaidMessagesPrice#84b88578 flags:# broadcast_messages_allowed:flags.0?true stars:long = Duraferap;
messageActionConferenceCall#2ffe2f7a flags:# missed:flags.0?true active:flags.1?true video:flags.4?true call_id:long duration:flags.2?int other_participants:flags.3?Vector<Neritelik> = Duraferap;
messageActionTodoCompletions#cc7c5c89 completed:Vector<int> incompleted:Vector<int> = Duraferap;
messageActionTodoAppendTasks#c7edbc83 list:Vector<Disigu> = Duraferap;
messageActionSuggestedPostApproval#ee7a1596 flags:# rejected:flags.0?true balance_too_low:flags.1?true reject_comment:flags.2?string schedule_date:flags.3?int price:flags.4?Rorune = Duraferap;
messageActionSuggestedPostSuccess#95ddcf69 price:Rorune = Duraferap;
messageActionSuggestedPostRefund#69f916f8 flags:# payer_initiated:flags.0?true = Duraferap;
messageActionGiftTon#a8a3c699 flags:# currency:string amount:long crypto_currency:string crypto_amount:long transaction_id:flags.0?string = Duraferap;
messageActionSuggestBirthday#2c8f2a25 birthday:Firelug = Duraferap;
messageActionStarGiftPurchaseOffer#774278d4 flags:# accepted:flags.0?true declined:flags.1?true gift:Nenatuti price:Rorune expires_at:int = Duraferap;
messageActionStarGiftPurchaseOfferDeclined#73ada76b flags:# expired:flags.0?true gift:Nenatuti price:Rorune = Duraferap;
messageActionNewCreatorPending#b07ed085 new_creator_id:long = Duraferap;
messageActionChangeCreator#e188503b new_creator_id:long = Duraferap;
messageActionNoForwardsToggle#bf7d6572 prev_value:Bool new_value:Bool = Duraferap;
messageActionNoForwardsRequest#3e2793ba flags:# expired:flags.0?true prev_value:Bool new_value:Bool = Duraferap;
messageActionPollAppendAnswer#9da1cd6c answer:Vepelid = Duraferap;
messageActionPollDeleteAnswer#399674dc answer:Vepelid = Duraferap;
messageActionManagedBotCreated#16605e3e bot_id:long = Duraferap;
messageActionChangeCommunity#5d20bae8 flags:# community_id:flags.0?long = Duraferap;
messageActionChatJoinedViaCommunity#4a8bfe80 community_id:long = Duraferap;
messageActionGramTransfer#9329ea33 flags:# comment_encrypted:flags.1?true amount:long peer_address:string transaction_id:string comment:flags.0?string = Duraferap;
messageActionWalletTonConnectRequest#69b8c4bf flags:# accepted:flags.2?true declined:flags.3?true session_id:long expires:int topic:flags.0?string trace_id:flags.1?string dapp_name:flags.4?string = Duraferap;
messageActionNoPaidMessagesTokenUsed#c1d2f1c6 = Duraferap;

dialog#fc89f7f3 flags:# pinned:flags.2?true unread_mark:flags.3?true view_forum_as_messages:flags.6?true peer:Neritelik top_message:int read_inbox_max_id:int read_outbox_max_id:int unread_count:int unread_mentions_count:int unread_reactions_count:int unread_poll_votes_count:int notify_settings:Zigefovob pts:flags.0?int draft:flags.1?Vutirufop folder_id:flags.4?int ttl_period:flags.5?int = Zonivor;
dialogFolder#71bd134c flags:# pinned:flags.2?true folder:Zetimug peer:Neritelik top_message:int unread_muted_peers_count:int unread_unmuted_peers_count:int unread_muted_messages_count:int unread_unmuted_messages_count:int = Zonivor;
dialogCommunity#f78a0973 flags:# pinned:flags.2?true community_id:long notify_settings:Zigefovob = Zonivor;

photoEmpty#2331b22d id:long = Potekusa;
photo#fb197a65 flags:# has_stickers:flags.0?true id:long access_hash:long file_reference:bytes date:int sizes:Vector<Dapuzug> video_sizes:flags.1?Vector<Butuvap> dc_id:int = Potekusa;

photoSizeEmpty#e17e23c type:string = Dapuzug;
photoSize#75c78e60 type:string w:int h:int size:int = Dapuzug;
photoCachedSize#21e1ad6 type:string w:int h:int bytes:bytes = Dapuzug;
photoStrippedSize#e0b0bc2e type:string bytes:bytes = Dapuzug;
photoSizeProgressive#fa3efb95 type:string w:int h:int sizes:Vector<int> = Dapuzug;
photoPathSize#d8214d41 type:string bytes:bytes = Dapuzug;

geoPointEmpty#1117dd5f = Zibimagev;
geoPoint#b2a2f663 flags:# long:double lat:double access_hash:long accuracy_radius:flags.0?int = Zibimagev;

auth.sentCode#5e002502 flags:# type:auth.Nozovop phone_code_hash:string next_type:flags.1?auth.Lupave timeout:flags.2?int = auth.Megazake;
auth.sentCodeSuccess#2390fe44 authorization:auth.Fumonurir = auth.Megazake;
auth.sentCodePaymentRequired#f8827ebf store_product:string phone_code_hash:string support_email_address:string support_email_subject:string premium_days:int currency:string amount:long = auth.Megazake;

auth.authorization#2ea2c0d4 flags:# setup_password_required:flags.1?true otherwise_relogin_days:flags.1?int tmp_sessions:flags.0?int future_auth_token:flags.2?bytes user:Peranupu = auth.Fumonurir;
auth.authorizationSignUpRequired#44747e9a flags:# terms_of_service:flags.0?help.Vikuko = auth.Fumonurir;

auth.exportedAuthorization#b434e2b8 id:long bytes:bytes = auth.Sevezo;

inputNotifyPeer#b8bc5b0c peer:Gobodo = Varilez;
inputNotifyUsers#193b4417 = Varilez;
inputNotifyChats#4a95e84e = Varilez;
inputNotifyBroadcasts#b1db7c7e = Varilez;
inputNotifyForumTopic#5c467992 peer:Gobodo top_msg_id:int = Varilez;
inputNotifyCommunity#27bb1adc community:Makonavif = Varilez;

inputPeerNotifySettings#cacb6ae2 flags:# show_previews:flags.0?Bool silent:flags.1?Bool mute_until:flags.2?int sound:flags.3?Lefako stories_muted:flags.6?Bool stories_hide_sender:flags.7?Bool stories_sound:flags.8?Lefako = Niluruluv;

peerNotifySettings#99622c0c flags:# show_previews:flags.0?Bool silent:flags.1?Bool mute_until:flags.2?int ios_sound:flags.3?Lefako android_sound:flags.4?Lefako other_sound:flags.5?Lefako stories_muted:flags.6?Bool stories_hide_sender:flags.7?Bool stories_ios_sound:flags.8?Lefako stories_android_sound:flags.9?Lefako stories_other_sound:flags.10?Lefako = Zigefovob;

peerSettings#f47741f7 flags:# report_spam:flags.0?true add_contact:flags.1?true block_contact:flags.2?true share_contact:flags.3?true need_contacts_exception:flags.4?true report_geo:flags.5?true autoarchived:flags.7?true invite_members:flags.8?true request_chat_broadcast:flags.10?true business_bot_paused:flags.11?true business_bot_can_reply:flags.12?true geo_distance:flags.6?int request_chat_title:flags.9?string request_chat_date:flags.9?int business_bot_id:flags.13?long business_bot_manage_url:flags.13?string charge_paid_message_stars:flags.14?long registration_month:flags.15?string phone_country:flags.16?string name_change_date:flags.17?int photo_change_date:flags.18?int = Famipe;

wallPaper#a437c3ed id:long flags:# creator:flags.0?true default:flags.1?true pattern:flags.3?true dark:flags.4?true access_hash:long slug:string document:Lasumiro settings:flags.2?Sevezosi = Gesudevu;
wallPaperNoFile#e0804116 id:long flags:# default:flags.1?true dark:flags.4?true settings:flags.2?Sevezosi = Gesudevu;

inputReportReasonSpam#58dbcab8 = Zumomasut;
inputReportReasonViolence#1e22c78d = Zumomasut;
inputReportReasonPornography#2e59d922 = Zumomasut;
inputReportReasonChildAbuse#adf44ee3 = Zumomasut;
inputReportReasonOther#c1e4a2b1 = Zumomasut;
inputReportReasonCopyright#9b89f93a = Zumomasut;
inputReportReasonGeoIrrelevant#dbd4feed = Zumomasut;
inputReportReasonFake#f5ddd6e7 = Zumomasut;
inputReportReasonIllegalDrugs#a8eb2be = Zumomasut;
inputReportReasonPersonalDetails#9ec7863d = Zumomasut;

userFull#b90c2afd flags:# blocked:flags.0?true phone_calls_available:flags.4?true phone_calls_private:flags.5?true can_pin_message:flags.7?true has_scheduled:flags.12?true video_calls_available:flags.13?true voice_messages_forbidden:flags.20?true translations_disabled:flags.23?true stories_pinned_available:flags.26?true blocked_my_stories_from:flags.27?true wallpaper_overridden:flags.28?true contact_require_premium:flags.29?true read_dates_private:flags.30?true flags2:# sponsored_enabled:flags2.7?true can_view_revenue:flags2.9?true bot_can_manage_emoji_status:flags2.10?true display_gifts_button:flags2.16?true noforwards_my_enabled:flags2.23?true noforwards_peer_enabled:flags2.24?true unofficial_security_risk:flags2.26?true id:long about:flags.1?string settings:Famipe personal_photo:flags.21?Potekusa profile_photo:flags.2?Potekusa fallback_photo:flags.22?Potekusa notify_settings:Zigefovob bot_info:flags.3?Kavile pinned_msg_id:flags.6?int common_chats_count:int folder_id:flags.11?int ttl_period:flags.14?int theme:flags.15?Relulebib private_forward_name:flags.16?string bot_group_admin_rights:flags.17?Pukerasof bot_broadcast_admin_rights:flags.18?Pukerasof wallpaper:flags.24?Gesudevu stories:flags.25?Gozomegis business_work_hours:flags2.0?Rifozirap business_location:flags2.1?Zufakozol business_greeting_message:flags2.2?Mivupaz business_away_message:flags2.3?Remefakup business_intro:flags2.4?Zobopakas birthday:flags2.5?Firelug personal_channel_id:flags2.6?long personal_channel_message:flags2.6?int stargifts_count:flags2.8?int starref_program:flags2.11?Disuram bot_verification:flags2.12?Duvebite send_paid_messages_stars:flags2.14?long disallowed_gifts:flags2.15?Nibusuko stars_rating:flags2.17?Luradoti stars_my_pending_rating:flags2.18?Luradoti stars_my_pending_rating_date:flags2.18?int main_tab:flags2.20?Rakakori saved_music:flags2.21?Lasumiro note:flags2.22?Norebap bot_manager_id:flags2.25?long wallet_card:flags2.19?wallet.Tuvazo share_theme:flags2.27?Zetaposu = Rupobopef;

contact#145ade0b user_id:long mutual:Bool = Rizita;

importedContact#c13e3c50 user_id:long client_id:long = Vubuvafar;

contactStatus#16d9703b user_id:long status:Vogudat = Niduteb;

contacts.contactsNotModified#b74ba9d2 = contacts.Pilifosuk;
contacts.contacts#eae87e42 contacts:Vector<Rizita> saved_count:int users:Vector<Peranupu> = contacts.Pilifosuk;

contacts.importedContacts#77d01c3b imported:Vector<Vubuvafar> popular_invites:Vector<Falivod> retry_contacts:Vector<long> users:Vector<Peranupu> = contacts.Vibebit;

contacts.blocked#ade1591 blocked:Vector<Bipazod> chats:Vector<Muguzevi> users:Vector<Peranupu> = contacts.Benofome;
contacts.blockedSlice#e1664194 count:int blocked:Vector<Bipazod> chats:Vector<Muguzevi> users:Vector<Peranupu> = contacts.Benofome;

messages.dialogs#15ba6c40 dialogs:Vector<Zonivor> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Tigigigu;
messages.dialogsSlice#71e094f3 count:int dialogs:Vector<Zonivor> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Tigigigu;
messages.dialogsNotModified#f0e3e596 count:int = messages.Tigigigu;

messages.messages#1d73e7ea messages:Vector<Lozavezu> topics:Vector<Norupa> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Ludofade;
messages.messagesSlice#5f206716 flags:# inexact:flags.1?true count:int next_rate:flags.0?int offset_id_offset:flags.2?int search_flood:flags.3?Zagazid messages:Vector<Lozavezu> topics:Vector<Norupa> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Ludofade;
messages.channelMessages#c776ba4e flags:# inexact:flags.1?true pts:int count:int offset_id_offset:flags.2?int messages:Vector<Lozavezu> topics:Vector<Norupa> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Ludofade;
messages.messagesNotModified#74535f21 count:int = messages.Ludofade;

messages.chats#64ff9fd5 chats:Vector<Muguzevi> = messages.Keluzovub;
messages.chatsSlice#9cd81144 count:int chats:Vector<Muguzevi> = messages.Keluzovub;

messages.chatFull#e5d7d19c full_chat:Vepogu chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Bazovupo;

messages.affectedHistory#b45c69d1 pts:int pts_count:int offset:int = messages.Fokila;

inputMessagesFilterEmpty#57e2f66c = Tibamokof;
inputMessagesFilterPhotos#9609a51c = Tibamokof;
inputMessagesFilterVideo#9fc00e65 = Tibamokof;
inputMessagesFilterPhotoVideo#56e9f0e4 = Tibamokof;
inputMessagesFilterDocument#9eddf188 = Tibamokof;
inputMessagesFilterUrl#7ef0dd87 = Tibamokof;
inputMessagesFilterGif#ffc86587 = Tibamokof;
inputMessagesFilterVoice#50f5c392 = Tibamokof;
inputMessagesFilterMusic#3751b49e = Tibamokof;
inputMessagesFilterChatPhotos#3a20ecb8 = Tibamokof;
inputMessagesFilterPhoneCalls#80c99768 flags:# missed:flags.0?true = Tibamokof;
inputMessagesFilterRoundVoice#7a7c17a4 = Tibamokof;
inputMessagesFilterRoundVideo#b549da53 = Tibamokof;
inputMessagesFilterMyMentions#c1f8e69a = Tibamokof;
inputMessagesFilterGeo#e7026d0d = Tibamokof;
inputMessagesFilterContacts#e062db83 = Tibamokof;
inputMessagesFilterPinned#1bb00451 = Tibamokof;
inputMessagesFilterPoll#fa2bc90a = Tibamokof;

updateNewMessage#1f2b0afd message:Lozavezu pts:int pts_count:int = Segaviz;
updateMessageID#4e90bfd6 id:int random_id:long = Segaviz;
updateDeleteMessages#a20db0e5 messages:Vector<int> pts:int pts_count:int = Segaviz;
updateUserTyping#2a17bf5c flags:# user_id:long top_msg_id:flags.0?int action:Mebegi = Segaviz;
updateChatUserTyping#83487af0 chat_id:long from_id:Neritelik action:Mebegi = Segaviz;
updateChatParticipants#7761198 participants:Zobakori = Segaviz;
updateUserStatus#e5bdf8de user_id:long status:Vogudat = Segaviz;
updateUserName#a7848924 user_id:long first_name:string last_name:string usernames:Vector<Morameban> = Segaviz;
updateNewAuthorization#8951abef flags:# unconfirmed:flags.0?true hash:long date:flags.0?int device:flags.0?string location:flags.0?string = Segaviz;
updateNewEncryptedMessage#12bcbd9a message:Fafumuf qts:int = Segaviz;
updateEncryptedChatTyping#1710f156 chat_id:int = Segaviz;
updateEncryption#b4a2e88d chat:Lilinuvut date:int = Segaviz;
updateEncryptedMessagesRead#38fe25b7 chat_id:int max_date:int date:int = Segaviz;
updateChatParticipantAdd#3dda5451 chat_id:long user_id:long inviter_id:long date:int version:int = Segaviz;
updateChatParticipantDelete#e32f3d77 chat_id:long user_id:long version:int = Segaviz;
updateDcOptions#8e5e9873 dc_options:Vector<Guvavabuz> = Segaviz;
updateNotifySettings#bec268ef peer:Vodofir notify_settings:Zigefovob = Segaviz;
updateServiceNotification#ebe46819 flags:# popup:flags.0?true invert_media:flags.2?true inbox_date:flags.1?int type:string message:string media:Nugapebes entities:Vector<Paruzofur> = Segaviz;
updatePrivacy#ee3b272a key:Dazizunip rules:Vector<Panugufe> = Segaviz;
updateUserPhone#5492a13 user_id:long phone:string = Segaviz;
updateReadHistoryInbox#9e84bc99 flags:# folder_id:flags.0?int peer:Neritelik top_msg_id:flags.1?int max_id:int still_unread_count:int pts:int pts_count:int = Segaviz;
updateReadHistoryOutbox#2f2f21bf peer:Neritelik max_id:int pts:int pts_count:int = Segaviz;
updateWebPage#7f891213 webpage:Bugimu pts:int pts_count:int = Segaviz;
updateReadMessagesContents#f8227181 flags:# messages:Vector<int> pts:int pts_count:int date:flags.0?int = Segaviz;
updateChannelTooLong#108d941f flags:# channel_id:long pts:flags.0?int = Segaviz;
updateChannel#635b4c09 channel_id:long = Segaviz;
updateNewChannelMessage#62ba04d9 message:Lozavezu pts:int pts_count:int = Segaviz;
updateReadChannelInbox#922e6e10 flags:# folder_id:flags.0?int channel_id:long max_id:int still_unread_count:int pts:int = Segaviz;
updateDeleteChannelMessages#c32d5b12 channel_id:long messages:Vector<int> pts:int pts_count:int = Segaviz;
updateChannelMessageViews#f226ac08 channel_id:long id:int views:int = Segaviz;
updateChatParticipantAdmin#d7ca61a2 chat_id:long user_id:long is_admin:Bool version:int = Segaviz;
updateNewStickerSet#688a30aa stickerset:messages.Fosikibit = Segaviz;
updateStickerSetsOrder#bb2d201 flags:# masks:flags.0?true emojis:flags.1?true order:Vector<long> = Segaviz;
updateStickerSets#31c24808 flags:# masks:flags.0?true emojis:flags.1?true = Segaviz;
updateSavedGifs#9375341e = Segaviz;
updateBotInlineQuery#496f379c flags:# query_id:long user_id:long query:string geo:flags.0?Zibimagev peer_type:flags.1?Nirovim offset:string = Segaviz;
updateBotInlineSend#12f12a07 flags:# user_id:long query:string geo:flags.0?Zibimagev id:string msg_id:flags.1?Gumeris = Segaviz;
updateEditChannelMessage#1b3f4df7 message:Lozavezu pts:int pts_count:int = Segaviz;
updateBotCallbackQuery#b9cfc48d flags:# query_id:long user_id:long peer:Neritelik msg_id:int chat_instance:long data:flags.0?bytes game_short_name:flags.1?string = Segaviz;
updateEditMessage#e40370a3 message:Lozavezu pts:int pts_count:int = Segaviz;
updateInlineBotCallbackQuery#691e9052 flags:# query_id:long user_id:long msg_id:Gumeris chat_instance:long data:flags.0?bytes game_short_name:flags.1?string = Segaviz;
updateReadChannelOutbox#b75f99a9 channel_id:long max_id:int = Segaviz;
updateDraftMessage#edfc111e flags:# peer:Neritelik top_msg_id:flags.0?int saved_peer_id:flags.1?Neritelik draft:Vutirufop = Segaviz;
updateReadFeaturedStickers#571d2742 = Segaviz;
updateRecentStickers#9a422c20 = Segaviz;
updateConfig#a229dd06 = Segaviz;
updatePtsChanged#3354678f = Segaviz;
updateChannelWebPage#2f2ba99f channel_id:long webpage:Bugimu pts:int pts_count:int = Segaviz;
updateDialogPinned#6e6fe51c flags:# pinned:flags.0?true folder_id:flags.1?int peer:Bavisovub = Segaviz;
updatePinnedDialogs#fa0f3ca2 flags:# folder_id:flags.1?int order:flags.0?Vector<Bavisovub> = Segaviz;
updateBotWebhookJSON#8317c0c3 data:Kafagu = Segaviz;
updateBotWebhookJSONQuery#9b9240a6 query_id:long data:Kafagu timeout:int = Segaviz;
updateBotShippingQuery#b5aefd7d query_id:long user_id:long payload:bytes shipping_address:Gisodege = Segaviz;
updateBotPrecheckoutQuery#8caa9a96 flags:# query_id:long user_id:long payload:bytes info:flags.0?Ralinez shipping_option_id:flags.1?string currency:string total_amount:long = Segaviz;
updatePhoneCall#ab0f6b1e phone_call:Darisen = Segaviz;
updateLangPackTooLong#46560264 lang_code:string = Segaviz;
updateLangPack#56022f4d difference:Fumesevum = Segaviz;
updateFavedStickers#e511996d = Segaviz;
updateChannelReadMessagesContents#25f324f7 flags:# channel_id:long top_msg_id:flags.0?int saved_peer_id:flags.1?Neritelik messages:Vector<int> = Segaviz;
updateContactsReset#7084a7be = Segaviz;
updateChannelAvailableMessages#b23fc698 channel_id:long available_min_id:int = Segaviz;
updateDialogUnreadMark#b658f23e flags:# unread:flags.0?true peer:Bavisovub saved_peer_id:flags.1?Neritelik = Segaviz;
updateMessagePoll#d64c522b flags:# peer:flags.1?Neritelik msg_id:flags.1?int top_msg_id:flags.2?int poll_id:long poll:flags.0?Kalada results:Vetatasit = Segaviz;
updateChatDefaultBannedRights#54c01850 peer:Neritelik default_banned_rights:Kenosemop version:int = Segaviz;
updateFolderPeers#19360dc0 folder_peers:Vector<Dazodade> pts:int pts_count:int = Segaviz;
updatePeerSettings#6a7e7366 peer:Neritelik settings:Famipe = Segaviz;
updatePeerLocated#b4afcfb0 peers:Vector<Gamopune> = Segaviz;
updateNewScheduledMessage#39a51dfb message:Lozavezu = Segaviz;
updateDeleteScheduledMessages#f2a71983 flags:# peer:Neritelik messages:Vector<int> sent_messages:flags.0?Vector<int> = Segaviz;
updateTheme#8216fba3 theme:Pupibam = Segaviz;
updateGeoLiveViewed#871fb939 peer:Neritelik msg_id:int = Segaviz;
updateLoginToken#564fe691 = Segaviz;
updateMessagePollVote#7699f014 poll_id:long peer:Neritelik options:Vector<bytes> positions:Vector<int> qts:int = Segaviz;
updateDialogFilter#26ffde7d flags:# id:int filter:flags.0?Vutesiv = Segaviz;
updateDialogFilterOrder#a5d72105 order:Vector<int> = Segaviz;
updateDialogFilters#3504914f = Segaviz;
updatePhoneCallSignalingData#2661bf09 phone_call_id:long data:bytes = Segaviz;
updateChannelMessageForwards#d29a27f4 channel_id:long id:int forwards:int = Segaviz;
updateReadChannelDiscussionInbox#d6b19546 flags:# channel_id:long top_msg_id:int read_max_id:int broadcast_id:flags.0?long broadcast_post:flags.0?int = Segaviz;
updateReadChannelDiscussionOutbox#695c9e7c channel_id:long top_msg_id:int read_max_id:int = Segaviz;
updatePeerBlocked#ebe07752 flags:# blocked:flags.0?true blocked_my_stories_from:flags.1?true peer_id:Neritelik = Segaviz;
updateChannelUserTyping#8c88c923 flags:# channel_id:long top_msg_id:flags.0?int from_id:Neritelik action:Mebegi = Segaviz;
updatePinnedMessages#ed85eab5 flags:# pinned:flags.0?true peer:Neritelik messages:Vector<int> pts:int pts_count:int = Segaviz;
updatePinnedChannelMessages#5bb98608 flags:# pinned:flags.0?true channel_id:long messages:Vector<int> pts:int pts_count:int = Segaviz;
updateChat#f89a6a4e chat_id:long = Segaviz;
updateGroupCallParticipants#f2ebdb4e call:Dazesi participants:Vector<Tisofir> version:int = Segaviz;
updateGroupCall#9d2216e0 flags:# live_story:flags.2?true peer:flags.1?Neritelik call:Gimudepa = Segaviz;
updatePeerHistoryTTL#bb9bb9a5 flags:# peer:Neritelik ttl_period:flags.0?int = Segaviz;
updateChatParticipant#d087663a flags:# chat_id:long date:int actor_id:long user_id:long prev_participant:flags.0?Fipozoro new_participant:flags.1?Fipozoro invite:flags.2?Duduli qts:int = Segaviz;
updateChannelParticipant#985d3abb flags:# via_chatlist:flags.3?true channel_id:long date:int actor_id:long user_id:long prev_participant:flags.0?Satakip new_participant:flags.1?Satakip invite:flags.2?Duduli qts:int = Segaviz;
updateBotStopped#c4870a49 user_id:long date:int stopped:Bool qts:int = Segaviz;
updateGroupCallConnection#b783982 flags:# presentation:flags.0?true params:Kafagu = Segaviz;
updateBotCommands#4d712f2e peer:Neritelik bot_id:long commands:Vector<Tareta> = Segaviz;
updatePendingJoinRequests#7063c3db peer:Neritelik requests_pending:int recent_requesters:Vector<long> = Segaviz;
updateBotChatInviteRequester#7cb34d79 flags:# peer:Neritelik date:int user_id:long about:string invite:Duduli qts:int query_id:flags.0?long = Segaviz;
updateMessageReactions#1e297bfa flags:# peer:Neritelik msg_id:int top_msg_id:flags.0?int saved_peer_id:flags.1?Neritelik reactions:Kovono = Segaviz;
updateAttachMenuBots#17b7a20b = Segaviz;
updateWebViewResultSent#1592b79d query_id:long = Segaviz;
updateBotMenuButton#14b85813 bot_id:long button:Tikafodil = Segaviz;
updateSavedRingtones#74d8be99 = Segaviz;
updateTranscribedAudio#84cd5a flags:# pending:flags.0?true peer:Neritelik msg_id:int transcription_id:long text:string = Segaviz;
updateReadFeaturedEmojiStickers#fb4c496c = Segaviz;
updateUserEmojiStatus#28373599 user_id:long emoji_status:Pivutop = Segaviz;
updateRecentEmojiStatuses#30f443db = Segaviz;
updateRecentReactions#6f7863f4 = Segaviz;
updateMoveStickerSetToTop#86fccf85 flags:# masks:flags.0?true emojis:flags.1?true stickerset:long = Segaviz;
updateMessageExtendedMedia#d5a41724 peer:Neritelik msg_id:int extended_media:Vector<Tepegas> = Segaviz;
updateUser#20529438 user_id:long = Segaviz;
updateAutoSaveSettings#ec05b097 = Segaviz;
updateStory#75b3b798 peer:Neritelik story:Lelaki = Segaviz;
updateReadStories#f74e932b peer:Neritelik max_id:int = Segaviz;
updateStoryID#1bf335b9 id:int random_id:long = Segaviz;
updateStoriesStealthMode#2c084dc1 stealth_mode:Riparaber = Segaviz;
updateSentStoryReaction#7d627683 peer:Neritelik story_id:int reaction:Zobegalo = Segaviz;
updateBotChatBoost#904dd49c peer:Neritelik boost:Momabula qts:int = Segaviz;
updateChannelViewForumAsMessages#7b68920 channel_id:long enabled:Bool = Segaviz;
updatePeerWallpaper#ae3f101d flags:# wallpaper_overridden:flags.1?true peer:Neritelik wallpaper:flags.0?Gesudevu = Segaviz;
updateBotMessageReaction#ac21d3ce peer:Neritelik msg_id:int date:int actor:Neritelik old_reactions:Vector<Zobegalo> new_reactions:Vector<Zobegalo> qts:int = Segaviz;
updateBotMessageReactions#9cb7759 peer:Neritelik msg_id:int date:int reactions:Vector<Nifitape> qts:int = Segaviz;
updateSavedDialogPinned#aeaf9e74 flags:# pinned:flags.0?true peer:Bavisovub = Segaviz;
updatePinnedSavedDialogs#686c85a6 flags:# order:flags.0?Vector<Bavisovub> = Segaviz;
updateSavedReactionTags#39c67432 = Segaviz;
updateSmsJob#f16269d4 job_id:string = Segaviz;
updateQuickReplies#f9470ab2 quick_replies:Vector<Bipido> = Segaviz;
updateNewQuickReply#f53da717 quick_reply:Bipido = Segaviz;
updateDeleteQuickReply#53e6f1ec shortcut_id:int = Segaviz;
updateQuickReplyMessage#3e050d0f message:Lozavezu = Segaviz;
updateDeleteQuickReplyMessages#566fe7cd shortcut_id:int messages:Vector<int> = Segaviz;
updateBotBusinessConnect#8ae5c97a connection:Pazaponi qts:int = Segaviz;
updateBotNewBusinessMessage#9ddb347c flags:# connection_id:string message:Lozavezu reply_to_message:flags.0?Lozavezu qts:int = Segaviz;
updateBotEditBusinessMessage#7df587c flags:# connection_id:string message:Lozavezu reply_to_message:flags.0?Lozavezu qts:int = Segaviz;
updateBotDeleteBusinessMessage#a02a982e connection_id:string peer:Neritelik messages:Vector<int> qts:int = Segaviz;
updateNewStoryReaction#1824e40b story_id:int peer:Neritelik reaction:Zobegalo = Segaviz;
updateStarsBalance#4e80a379 balance:Rorune = Segaviz;
updateBusinessBotCallbackQuery#1ea2fda7 flags:# query_id:long user_id:long connection_id:string message:Lozavezu reply_to_message:flags.2?Lozavezu chat_instance:long data:flags.0?bytes = Segaviz;
updateStarsRevenueStatus#a584b019 peer:Neritelik status:Zozofe = Segaviz;
updateBotPurchasedPaidMedia#283bd312 user_id:long payload:string qts:int = Segaviz;
updatePaidReactionPrivacy#8b725fce private:Bepodadi = Segaviz;
updateSentPhoneCode#504aa18f sent_code:auth.Megazake = Segaviz;
updateGroupCallChainBlocks#a477288f call:Dazesi sub_chain_id:int blocks:Vector<bytes> next_offset:int = Segaviz;
updateReadMonoForumInbox#77b0e372 channel_id:long saved_peer_id:Neritelik read_max_id:int = Segaviz;
updateReadMonoForumOutbox#a4a79376 channel_id:long saved_peer_id:Neritelik read_max_id:int = Segaviz;
updateMonoForumNoPaidException#9f812b08 flags:# exception:flags.0?true channel_id:long saved_peer_id:Neritelik = Segaviz;
updateGroupCallMessage#d8326f0d call:Dazesi message:Divobivam = Segaviz;
updateGroupCallEncryptedMessage#c957a766 call:Dazesi from_id:Neritelik encrypted_message:bytes = Segaviz;
updatePinnedForumTopic#683b2c52 flags:# pinned:flags.0?true peer:Neritelik topic_id:int = Segaviz;
updatePinnedForumTopics#def143d0 flags:# peer:Neritelik order:flags.0?Vector<int> = Segaviz;
updateDeleteGroupCallMessages#3e85e92c call:Dazesi messages:Vector<int> = Segaviz;
updateStarGiftAuctionState#48e246c2 gift_id:long state:Pesinibal = Segaviz;
updateStarGiftAuctionUserState#dc58f31e gift_id:long user_state:Susipu = Segaviz;
updateEmojiGameInfo#fb9c547a info:messages.Futufus = Segaviz;
updateStarGiftCraftFail#ac072444 = Segaviz;
updateChatParticipantRank#bd8367b9 chat_id:long user_id:long rank:string version:int = Segaviz;
updateManagedBot#4880ed9a user_id:long bot_id:long qts:int = Segaviz;
updateBotGuestChatQuery#cdd4093d flags:# query_id:long message:Lozavezu reference_messages:flags.0?Vector<Lozavezu> qts:int = Segaviz;
updateAiComposeTones#8c0f91fb = Segaviz;
updateJoinChatWebViewDecision#bdac7e70 peer:Neritelik query_id:long result:Konori = Segaviz;
updateNewBotConnection#b22083a6 flags:# confirmed:flags.0?true bot_id:long date:flags.1?int device:flags.1?string location:flags.1?string = Segaviz;
updateWebBrowserSettings#c39a2ade flags:# open_external_browser:flags.0?true display_close_button:flags.1?true = Segaviz;
updateWebBrowserException#140502d1 flags:# delete:flags.1?true open_external_browser:flags.0?Bool exception:Bagoti = Segaviz;
updateNewEphemeralMessage#20bcbba1 message:Sibatesiv = Segaviz;
updateDeleteEphemeralMessages#56dbfcf8 peer:Neritelik ids:Vector<int> = Segaviz;
updateEditEphemeralMessage#4bbb8f01 message:Sibatesiv = Segaviz;
updateEphemeralBotCallbackQuery#7c1079d6 flags:# query_id:long user_id:long peer:flags.0?Neritelik msg_id:int data:bytes chat_instance:flags.1?long message:Sibatesiv = Segaviz;
updateBotStarsSubscription#6c0d8e23 flags:# canceled:flags.0?true payment_failed:flags.1?true restored:flags.2?true user_id:long payload:bytes qts:int = Segaviz;
updateWalletState#6ac3f2aa state:Gifakuf = Segaviz;
updateSentWalletTransaction#b1434d4a flags:# gasless:flags.0?true msg_hash:string transaction:flags.1?Furirora = Segaviz;
updateWalletGaslessInfo#a8ae1cac flags:# available:flags.0?true left:int reset_at:int min_amount:long relayer_address:string = Segaviz;
updateWalletTonConnectSession#50a38e0e session:Tudigen = Segaviz;
updateWalletTonConnectPendingDisconnect#d1ee8199 session_ids:Vector<long> = Segaviz;
updateEditForumTopic#2366665c flags:# peer:Neritelik topic_id:int title:flags.0?string icon_emoji_id:flags.1?long closed:flags.2?Bool hidden:flags.3?Bool = Segaviz;
updateBotWidgetQuery#b373fe68 flags:# query_id:long query_type:Kinusapar user_id:long peer:Neritelik msg_id:int chat_instance:long chat_type:string data:bytes widget_id:flags.0?long wallet_card:flags.1?wallet.Tuvazo = Segaviz;
updateInlineBotWidgetQuery#a5f07e08 flags:# query_id:long query_type:Kinusapar user_id:long inline_message_id:Gumeris chat_instance:long chat_type:string data:bytes widget_id:flags.0?long wallet_card:flags.1?wallet.Tuvazo = Segaviz;
updateBotWidgetCopyQuery#fa89bef7 flags:# query_id:long query_type:Kinusapar user_id:long data:bytes widget_id:long wallet_card:flags.1?wallet.Tuvazo = Segaviz;
updateMessageWidgetData#bbb078dd flags:# peer:Neritelik msg_id:int public_data:flags.0?string public_data_hash:flags.0?long chat_data:flags.1?string pts:int pts_count:int = Segaviz;
updateTranscribedAudioFile#734c2e7b flags:# pending:flags.0?true transcription_id:long text:string = Segaviz;

updates.state#a56c2a3e pts:int qts:int date:int seq:int unread_count:int = updates.Fozalud;

updates.differenceEmpty#5d75a138 date:int seq:int = updates.Lumedizuv;
updates.difference#f49ca0 new_messages:Vector<Lozavezu> new_encrypted_messages:Vector<Fafumuf> other_updates:Vector<Segaviz> chats:Vector<Muguzevi> users:Vector<Peranupu> state:updates.Fozalud = updates.Lumedizuv;
updates.differenceSlice#a8fb1981 new_messages:Vector<Lozavezu> new_encrypted_messages:Vector<Fafumuf> other_updates:Vector<Segaviz> chats:Vector<Muguzevi> users:Vector<Peranupu> intermediate_state:updates.Fozalud = updates.Lumedizuv;
updates.differenceTooLong#4afe8f6d pts:int = updates.Lumedizuv;

updatesTooLong#e317af7e = Satiri;
updateShortMessage#313bc7f8 flags:# out:flags.1?true mentioned:flags.4?true media_unread:flags.5?true silent:flags.13?true id:int user_id:long message:string pts:int pts_count:int date:int fwd_from:flags.2?Togadapof via_bot_id:flags.11?long reply_to:flags.3?Zevekere entities:flags.7?Vector<Paruzofur> ttl_period:flags.25?int = Satiri;
updateShortChatMessage#4d6deea5 flags:# out:flags.1?true mentioned:flags.4?true media_unread:flags.5?true silent:flags.13?true id:int from_id:long chat_id:long message:string pts:int pts_count:int date:int fwd_from:flags.2?Togadapof via_bot_id:flags.11?long reply_to:flags.3?Zevekere entities:flags.7?Vector<Paruzofur> ttl_period:flags.25?int = Satiri;
updateShort#78d4dec1 update:Segaviz date:int = Satiri;
updatesCombined#725b04c3 updates:Vector<Segaviz> users:Vector<Peranupu> chats:Vector<Muguzevi> date:int seq_start:int seq:int = Satiri;
updates#74ae4240 updates:Vector<Segaviz> users:Vector<Peranupu> chats:Vector<Muguzevi> date:int seq:int = Satiri;
updateShortSentMessage#9015e101 flags:# out:flags.1?true id:int pts:int pts_count:int date:int media:flags.9?Nugapebes entities:flags.7?Vector<Paruzofur> ttl_period:flags.25?int = Satiri;

photos.photos#8dca6aa5 photos:Vector<Potekusa> users:Vector<Peranupu> = photos.Basafop;
photos.photosSlice#15051f54 count:int photos:Vector<Potekusa> users:Vector<Peranupu> = photos.Basafop;

photos.photo#20212ca8 photo:Potekusa users:Vector<Peranupu> = photos.Zemetu;

upload.file#96a18d5 type:storage.Bobira mtime:int bytes:bytes = upload.Vitumo;
upload.fileCdnRedirect#f18cda44 dc_id:int file_token:bytes encryption_key:bytes encryption_iv:bytes file_hashes:Vector<Daruger> = upload.Vitumo;

dcOption#18b7a10d flags:# ipv6:flags.0?true media_only:flags.1?true tcpo_only:flags.2?true cdn:flags.3?true static:flags.4?true this_port_only:flags.5?true id:int ip_address:string port:int secret:flags.10?bytes = Guvavabuz;

config#cc1a241e flags:# default_p2p_contacts:flags.3?true preload_featured_stickers:flags.4?true revoke_pm_inbox:flags.6?true blocked_mode:flags.8?true force_try_ipv6:flags.14?true date:int expires:int test_mode:Bool this_dc:int dc_options:Vector<Guvavabuz> dc_txt_domain_name:string chat_size_max:int megagroup_size_max:int forwarded_count_max:int online_update_period_ms:int offline_blur_timeout_ms:int offline_idle_timeout_ms:int online_cloud_timeout_ms:int notify_cloud_delay_ms:int notify_default_delay_ms:int push_chat_period_ms:int push_chat_limit:int edit_time_limit:int revoke_time_limit:int revoke_pm_time_limit:int rating_e_decay:int stickers_recent_limit:int channels_read_media_period:int tmp_sessions:flags.0?int call_receive_timeout_ms:int call_ring_timeout_ms:int call_connect_timeout_ms:int call_packet_timeout_ms:int me_url_prefix:string autoupdate_url_prefix:flags.7?string gif_search_username:flags.9?string venue_search_username:flags.10?string img_search_username:flags.11?string static_maps_provider:flags.12?string caption_length_max:int message_length_max:int webfile_dc_id:int suggested_lang_code:flags.2?string lang_pack_version:flags.2?int base_lang_pack_version:flags.2?int reactions_default:flags.15?Zobegalo autologin_token:flags.16?string = Revufubi;

nearestDc#8e1a1775 country:string this_dc:int nearest_dc:int = Guvomopak;

help.appUpdate#ccbbce30 flags:# can_not_skip:flags.0?true id:int version:string text:string entities:Vector<Paruzofur> document:flags.1?Lasumiro url:flags.2?string sticker:flags.3?Lasumiro = help.Vapemolo;
help.noAppUpdate#c45a6536 = help.Vapemolo;

help.inviteText#18cb9f78 message:string = help.Rokide;

encryptedChatEmpty#ab7ec0a0 id:int = Lilinuvut;
encryptedChatWaiting#66b25953 id:int access_hash:long date:int admin_id:long participant_id:long = Lilinuvut;
encryptedChatRequested#48f1d94c flags:# folder_id:flags.0?int id:int access_hash:long date:int admin_id:long participant_id:long g_a:bytes = Lilinuvut;
encryptedChat#61f0d4c7 id:int access_hash:long date:int admin_id:long participant_id:long g_a_or_b:bytes key_fingerprint:long = Lilinuvut;
encryptedChatDiscarded#1e1c7c45 flags:# history_deleted:flags.0?true id:int = Lilinuvut;

inputEncryptedChat#f141b5e1 chat_id:int access_hash:long = Susosem;

encryptedFileEmpty#c21f497e = Nilonuv;
encryptedFile#a8008cd8 id:long access_hash:long size:long dc_id:int key_fingerprint:int = Nilonuv;

inputEncryptedFileEmpty#1837c364 = Vokenu;
inputEncryptedFileUploaded#64bd0306 id:long parts:int md5_checksum:string key_fingerprint:int = Vokenu;
inputEncryptedFile#5a17b5e5 id:long access_hash:long = Vokenu;
inputEncryptedFileBigUploaded#2dc173c8 id:long parts:int key_fingerprint:int = Vokenu;

encryptedMessage#ed18c118 random_id:long chat_id:int date:int bytes:bytes file:Nilonuv = Fafumuf;
encryptedMessageService#23734b06 random_id:long chat_id:int date:int bytes:bytes = Fafumuf;

messages.dhConfigNotModified#c0e24635 random:bytes = messages.Dapegu;
messages.dhConfig#2c221edd g:int p:bytes version:int random:bytes = messages.Dapegu;

messages.sentEncryptedMessage#560f8935 date:int = messages.Marova;
messages.sentEncryptedFile#9493ff32 date:int file:Nilonuv = messages.Marova;

inputDocumentEmpty#72f0eaae = Zimutar;
inputDocument#1abfb575 id:long access_hash:long file_reference:bytes = Zimutar;

documentEmpty#36f8c871 id:long = Lasumiro;
document#8fd4c4d8 flags:# id:long access_hash:long file_reference:bytes date:int mime_type:string size:long thumbs:flags.0?Vector<Dapuzug> video_thumbs:flags.1?Vector<Butuvap> dc_id:int attributes:Vector<Bapiru> = Lasumiro;

help.support#17c6b5f6 phone_number:string user:Peranupu = help.Kefitopa;

notifyPeer#9fd40bd8 peer:Neritelik = Vodofir;
notifyUsers#b4c83b4c = Vodofir;
notifyChats#c007cec3 = Vodofir;
notifyBroadcasts#d612e8ef = Vodofir;
notifyForumTopic#226e6308 peer:Neritelik top_msg_id:int = Vodofir;
notifyCommunity#be376999 community_id:long = Vodofir;

sendMessageTypingAction#16bf744e = Mebegi;
sendMessageCancelAction#fd5ec8f5 = Mebegi;
sendMessageRecordVideoAction#a187d66f = Mebegi;
sendMessageUploadVideoAction#e9763aec progress:int = Mebegi;
sendMessageRecordAudioAction#d52f73f7 = Mebegi;
sendMessageUploadAudioAction#f351d7ab progress:int = Mebegi;
sendMessageUploadPhotoAction#d1d34a26 progress:int = Mebegi;
sendMessageUploadDocumentAction#aa0cd9e4 progress:int = Mebegi;
sendMessageGeoLocationAction#176f8ba1 = Mebegi;
sendMessageChooseContactAction#628cbc6f = Mebegi;
sendMessageGamePlayAction#dd6a8f48 = Mebegi;
sendMessageRecordRoundAction#88f27fbc = Mebegi;
sendMessageUploadRoundAction#243e1c66 progress:int = Mebegi;
speakingInGroupCallAction#d92c2285 = Mebegi;
sendMessageHistoryImportAction#dbda9246 progress:int = Mebegi;
sendMessageChooseStickerAction#b05ac6b1 = Mebegi;
sendMessageEmojiInteraction#25972bcb emoticon:string msg_id:int interaction:Kafagu = Mebegi;
sendMessageEmojiInteractionSeen#b665902e emoticon:string = Mebegi;
sendMessageTextDraftAction#3630b85a flags:# can_stop:flags.0?true keep_on_stop:flags.1?true random_id:long text:Norebap = Mebegi;
inputSendMessageRichMessageDraftAction#a937c7be flags:# can_stop:flags.0?true keep_on_stop:flags.1?true random_id:long rich_message:Tivavoba = Mebegi;
sendMessageRichMessageDraftAction#52564893 flags:# can_stop:flags.0?true keep_on_stop:flags.1?true random_id:long rich_message:Tifelu = Mebegi;
sendMessageStopDraftAction#fbf902b0 random_id:long = Mebegi;

contacts.found#b3134d9d my_results:Vector<Neritelik> results:Vector<Neritelik> chats:Vector<Muguzevi> users:Vector<Peranupu> = contacts.Vugefami;

inputPrivacyKeyStatusTimestamp#4f96cb18 = Kekupof;
inputPrivacyKeyChatInvite#bdfb0426 = Kekupof;
inputPrivacyKeyPhoneCall#fabadc5f = Kekupof;
inputPrivacyKeyPhoneP2P#db9e70d2 = Kekupof;
inputPrivacyKeyForwards#a4dd4c08 = Kekupof;
inputPrivacyKeyProfilePhoto#5719bacc = Kekupof;
inputPrivacyKeyPhoneNumber#352dafa = Kekupof;
inputPrivacyKeyAddedByPhone#d1219bdd = Kekupof;
inputPrivacyKeyVoiceMessages#aee69d68 = Kekupof;
inputPrivacyKeyAbout#3823cc40 = Kekupof;
inputPrivacyKeyBirthday#d65a11cc = Kekupof;
inputPrivacyKeyStarGiftsAutoSave#e1732341 = Kekupof;
inputPrivacyKeyNoPaidMessages#bdc597b4 = Kekupof;
inputPrivacyKeySavedMusic#4dbe9226 = Kekupof;

privacyKeyStatusTimestamp#bc2eab30 = Dazizunip;
privacyKeyChatInvite#500e6dfa = Dazizunip;
privacyKeyPhoneCall#3d662b7b = Dazizunip;
privacyKeyPhoneP2P#39491cc8 = Dazizunip;
privacyKeyForwards#69ec56a3 = Dazizunip;
privacyKeyProfilePhoto#96151fed = Dazizunip;
privacyKeyPhoneNumber#d19ae46d = Dazizunip;
privacyKeyAddedByPhone#42ffd42b = Dazizunip;
privacyKeyVoiceMessages#697f414 = Dazizunip;
privacyKeyAbout#a486b761 = Dazizunip;
privacyKeyBirthday#2000a518 = Dazizunip;
privacyKeyStarGiftsAutoSave#2ca4fdf8 = Dazizunip;
privacyKeyNoPaidMessages#17d348d2 = Dazizunip;
privacyKeySavedMusic#ff7a571b = Dazizunip;

inputPrivacyValueAllowContacts#d09e07b = Bufepebir;
inputPrivacyValueAllowAll#184b35ce = Bufepebir;
inputPrivacyValueAllowUsers#131cc67f users:Vector<Memumope> = Bufepebir;
inputPrivacyValueDisallowContacts#ba52007 = Bufepebir;
inputPrivacyValueDisallowAll#d66b66c9 = Bufepebir;
inputPrivacyValueDisallowUsers#90110467 users:Vector<Memumope> = Bufepebir;
inputPrivacyValueAllowChatParticipants#840649cf chats:Vector<long> = Bufepebir;
inputPrivacyValueDisallowChatParticipants#e94f0f86 chats:Vector<long> = Bufepebir;
inputPrivacyValueAllowCloseFriends#2f453e49 = Bufepebir;
inputPrivacyValueAllowPremium#77cdc9f1 = Bufepebir;
inputPrivacyValueAllowBots#5a4fcce5 = Bufepebir;
inputPrivacyValueDisallowBots#c4e57915 = Bufepebir;

privacyValueAllowContacts#fffe1bac = Panugufe;
privacyValueAllowAll#65427b82 = Panugufe;
privacyValueAllowUsers#b8905fb2 users:Vector<long> = Panugufe;
privacyValueDisallowContacts#f888fa1a = Panugufe;
privacyValueDisallowAll#8b73e763 = Panugufe;
privacyValueDisallowUsers#e4621141 users:Vector<long> = Panugufe;
privacyValueAllowChatParticipants#6b134e8e chats:Vector<long> = Panugufe;
privacyValueDisallowChatParticipants#41c87565 chats:Vector<long> = Panugufe;
privacyValueAllowCloseFriends#f7e8d89b = Panugufe;
privacyValueAllowPremium#ece9814b = Panugufe;
privacyValueAllowBots#21461b5d = Panugufe;
privacyValueDisallowBots#f6a5f82f = Panugufe;

account.privacyRules#50a04e45 rules:Vector<Panugufe> chats:Vector<Muguzevi> users:Vector<Peranupu> = account.Lebudal;

accountDaysTTL#b8d0afdf days:int = Tivapelur;

documentAttributeImageSize#6c37c15c w:int h:int = Bapiru;
documentAttributeAnimated#11b58939 = Bapiru;
documentAttributeSticker#6319d612 flags:# mask:flags.1?true alt:string stickerset:Fifare mask_coords:flags.0?Bidureti = Bapiru;
documentAttributeVideo#43c57c48 flags:# round_message:flags.0?true supports_streaming:flags.1?true nosound:flags.3?true duration:double w:int h:int preload_prefix_size:flags.2?int video_start_ts:flags.4?double video_codec:flags.5?string = Bapiru;
documentAttributeAudio#9852f9c6 flags:# voice:flags.10?true duration:int title:flags.0?string performer:flags.1?string waveform:flags.2?bytes = Bapiru;
documentAttributeFilename#15590068 file_name:string = Bapiru;
documentAttributeHasStickers#9801d2f7 = Bapiru;
documentAttributeCustomEmoji#fd149899 flags:# free:flags.0?true text_color:flags.1?true alt:string stickerset:Fifare = Bapiru;

messages.stickersNotModified#f1749a22 = messages.Nufamoz;
messages.stickers#30a6ec7e hash:long stickers:Vector<Lasumiro> = messages.Nufamoz;

stickerPack#12b299d4 emoticon:string documents:Vector<long> = Pukesan;

messages.allStickersNotModified#e86602c3 = messages.Fonofetav;
messages.allStickers#cdbbcebb hash:long sets:Vector<Gilupeset> = messages.Fonofetav;

messages.affectedMessages#84d19185 pts:int pts_count:int = messages.Robunuzik;

webPageEmpty#211a1788 flags:# id:long url:flags.0?string = Bugimu;
webPagePending#b0d13e47 flags:# id:long url:flags.0?string date:int = Bugimu;
webPage#e89c45b2 flags:# has_large_media:flags.13?true video_cover_photo:flags.14?true id:long url:string display_url:string hash:int type:flags.0?string site_name:flags.1?string title:flags.2?string description:flags.3?string photo:flags.4?Potekusa embed_url:flags.5?string embed_type:flags.5?string embed_width:flags.6?int embed_height:flags.6?int duration:flags.7?int author:flags.8?string document:flags.9?Lasumiro cached_page:flags.10?Dakisu attributes:flags.12?Vector<Fivuzapi> = Bugimu;
webPageNotModified#7311ca11 flags:# cached_page_views:flags.0?int = Bugimu;

authorization#ad01d61d flags:# current:flags.0?true official_app:flags.1?true password_pending:flags.2?true encrypted_requests_disabled:flags.3?true call_requests_disabled:flags.4?true unconfirmed:flags.5?true hash:long device_model:string platform:string system_version:string api_id:int app_name:string app_version:string date_created:int date_active:int ip:string country:string region:string = Semifine;

account.authorizations#4bff8ea0 authorization_ttl_days:int authorizations:Vector<Semifine> = account.Zuzisel;

account.password#957b50fb flags:# has_recovery:flags.0?true has_secure_values:flags.1?true has_password:flags.2?true current_algo:flags.2?Kolumal srp_B:flags.2?bytes srp_id:flags.2?long hint:flags.3?string email_unconfirmed_pattern:flags.4?string new_algo:Kolumal new_secure_algo:Nilini secure_random:bytes pending_reset_date:flags.5?int login_email_pattern:flags.6?string = account.Porefuva;

account.passwordSettings#9a5c33e5 flags:# email:flags.0?string secure_settings:flags.1?Reziturod = account.Favekesu;

account.passwordInputSettings#c23727c9 flags:# new_algo:flags.0?Kolumal new_password_hash:flags.0?bytes hint:flags.0?string email:flags.1?string new_secure_settings:flags.2?Reziturod = account.Nirokis;

auth.passwordRecovery#137948a5 email_pattern:string = auth.Dokeduve;

receivedNotifyMessage#a384b779 id:int flags:int = Lipezag;

chatInviteExported#a22cbd96 flags:# revoked:flags.0?true permanent:flags.5?true request_needed:flags.6?true link:string admin_id:long date:int start_date:flags.4?int expire_date:flags.1?int usage_limit:flags.2?int usage:flags.3?int requested:flags.7?int subscription_expired:flags.10?int title:flags.8?string subscription_pricing:flags.9?Dimukuru = Duduli;
chatInvitePublicJoinRequests#ed107ab7 = Duduli;

chatInviteAlready#5a686d7c chat:Muguzevi = Sivere;
chatInvite#5c9d3702 flags:# channel:flags.0?true broadcast:flags.1?true public:flags.2?true megagroup:flags.3?true request_needed:flags.6?true verified:flags.7?true scam:flags.8?true fake:flags.9?true can_refulfill_subscription:flags.11?true title:string about:flags.5?string photo:Potekusa participants_count:int participants:flags.4?Vector<Peranupu> color:int subscription_pricing:flags.10?Dimukuru subscription_form_id:flags.12?long bot_verification:flags.13?Duvebite = Sivere;
chatInvitePeek#61695cb0 chat:Muguzevi expires:int = Sivere;

inputStickerSetEmpty#ffb62b95 = Fifare;
inputStickerSetID#9de7a269 id:long access_hash:long = Fifare;
inputStickerSetShortName#861cc8a0 short_name:string = Fifare;
inputStickerSetAnimatedEmoji#28703c8 = Fifare;
inputStickerSetDice#e67f520e emoticon:string = Fifare;
inputStickerSetAnimatedEmojiAnimations#cde3739 = Fifare;
inputStickerSetPremiumGifts#c88b3b02 = Fifare;
inputStickerSetEmojiGenericAnimations#4c4d4ce = Fifare;
inputStickerSetEmojiDefaultStatuses#29d0f5ee = Fifare;
inputStickerSetEmojiDefaultTopicIcons#44c1f8e9 = Fifare;
inputStickerSetEmojiChannelDefaultStatuses#49748553 = Fifare;
inputStickerSetTonGifts#1cf671a0 = Fifare;

stickerSet#2dd14edc flags:# archived:flags.1?true official:flags.2?true masks:flags.3?true emojis:flags.7?true text_color:flags.9?true channel_emoji_status:flags.10?true creator:flags.11?true installed_date:flags.0?int id:long access_hash:long title:string short_name:string thumbs:flags.4?Vector<Dapuzug> thumb_dc_id:flags.4?int thumb_version:flags.4?int thumb_document_id:flags.8?long count:int hash:int = Gilupeset;

messages.stickerSet#6e153f16 set:Gilupeset packs:Vector<Pukesan> keywords:Vector<Dasakod> documents:Vector<Lasumiro> = messages.Fosikibit;
messages.stickerSetNotModified#d3f924eb = messages.Fosikibit;

botCommand#9852d6d2 flags:# ephemeral:flags.0?true command:string description:string = Tareta;

botInfo#4d8a0299 flags:# has_preview_medias:flags.6?true user_id:flags.0?long description:flags.1?string description_photo:flags.4?Potekusa description_document:flags.5?Lasumiro commands:flags.2?Vector<Tareta> menu_button:flags.3?Tikafodil privacy_policy_url:flags.7?string app_settings:flags.8?Vogonuf verifier_settings:flags.9?Manido = Kavile;

keyboardButton#2f67a72f flags:# style:flags.10?Folubap text:string type:Somono = Vodimo;

keyboardButtonRow#77608b83 buttons:Vector<Vodimo> = Milunepu;

replyKeyboardHide#a03e5b85 flags:# selective:flags.2?true = Dudipe;
replyKeyboardForceReply#86b40b08 flags:# single_use:flags.1?true selective:flags.2?true placeholder:flags.3?string = Dudipe;
replyKeyboardMarkup#85dd99d1 flags:# resize:flags.0?true single_use:flags.1?true selective:flags.2?true persistent:flags.4?true force_reply:flags.5?true rows:Vector<Milunepu> placeholder:flags.3?string = Dudipe;
replyInlineMarkup#b2b15770 flags:# force_reply:flags.5?true rows:Vector<Bodotaki> = Dudipe;

messageEntityUnknown#bb92ba95 offset:int length:int = Paruzofur;
messageEntityMention#fa04579d offset:int length:int = Paruzofur;
messageEntityHashtag#6f635b0d offset:int length:int = Paruzofur;
messageEntityBotCommand#6cef8ac7 offset:int length:int = Paruzofur;
messageEntityUrl#6ed02538 offset:int length:int = Paruzofur;
messageEntityEmail#64e475c2 offset:int length:int = Paruzofur;
messageEntityBold#bd610bc9 offset:int length:int = Paruzofur;
messageEntityItalic#826f8b60 offset:int length:int = Paruzofur;
messageEntityCode#28a20571 offset:int length:int = Paruzofur;
messageEntityPre#73924be0 offset:int length:int language:string = Paruzofur;
messageEntityTextUrl#76a6d327 offset:int length:int url:string = Paruzofur;
messageEntityMentionName#dc7b1140 offset:int length:int user_id:long = Paruzofur;
inputMessageEntityMentionName#208e68c9 offset:int length:int user_id:Memumope = Paruzofur;
messageEntityPhone#9b69e34b offset:int length:int = Paruzofur;
messageEntityCashtag#4c4e743f offset:int length:int = Paruzofur;
messageEntityUnderline#9c4e7e8b offset:int length:int = Paruzofur;
messageEntityStrike#bf0693d4 offset:int length:int = Paruzofur;
messageEntityBankCard#761e6af4 offset:int length:int = Paruzofur;
messageEntitySpoiler#32ca960f offset:int length:int = Paruzofur;
messageEntityCustomEmoji#c8cf05f8 offset:int length:int document_id:long = Paruzofur;
messageEntityBlockquote#f1ccaaac flags:# collapsed:flags.0?true offset:int length:int = Paruzofur;
messageEntityFormattedDate#904ac7c7 flags:# relative:flags.0?true short_time:flags.1?true long_time:flags.2?true short_date:flags.3?true long_date:flags.4?true day_of_week:flags.5?true offset:int length:int date:int = Paruzofur;
messageEntityDiffInsert#71777116 offset:int length:int = Paruzofur;
messageEntityDiffReplace#c6c1e5a7 offset:int length:int old_text:string = Paruzofur;
messageEntityDiffDelete#652c1c5 offset:int length:int = Paruzofur;
messageEntityTonAddress#fdabbfcd offset:int length:int = Paruzofur;

inputChannelEmpty#ee8c1e86 = Makonavif;
inputChannel#f35aec28 channel_id:long access_hash:long = Makonavif;
inputChannelFromMessage#5b934f9d peer:Gobodo msg_id:int channel_id:long = Makonavif;

contacts.resolvedPeer#7f077ad9 peer:Neritelik chats:Vector<Muguzevi> users:Vector<Peranupu> = contacts.Magimike;

messageRange#ae30253 min_id:int max_id:int = Rotapu;

updates.channelDifferenceEmpty#3e11affb flags:# final:flags.0?true pts:int timeout:flags.1?int = updates.Gadobuva;
updates.channelDifferenceTooLong#a4bcc6fe flags:# final:flags.0?true timeout:flags.1?int dialog:Zonivor messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = updates.Gadobuva;
updates.channelDifference#2064674e flags:# final:flags.0?true pts:int timeout:flags.1?int new_messages:Vector<Lozavezu> other_updates:Vector<Segaviz> chats:Vector<Muguzevi> users:Vector<Peranupu> = updates.Gadobuva;

channelMessagesFilterEmpty#94d42ee7 = Doremap;
channelMessagesFilter#cd77d957 flags:# exclude_new_messages:flags.1?true ranges:Vector<Rotapu> = Doremap;

channelParticipant#1bd54456 flags:# user_id:long date:int subscription_until_date:flags.0?int rank:flags.2?string = Satakip;
channelParticipantSelf#a9478a1a flags:# via_request:flags.0?true user_id:long inviter_id:long date:int subscription_until_date:flags.1?int rank:flags.2?string = Satakip;
channelParticipantCreator#2fe601d3 flags:# user_id:long admin_rights:Pukerasof rank:flags.0?string = Satakip;
channelParticipantAdmin#34c3bb53 flags:# can_edit:flags.0?true self:flags.1?true user_id:long inviter_id:flags.1?long promoted_by:long date:int admin_rights:Pukerasof rank:flags.2?string = Satakip;
channelParticipantBanned#d5f0ad91 flags:# left:flags.0?true peer:Neritelik kicked_by:long date:int banned_rights:Kenosemop rank:flags.2?string = Satakip;
channelParticipantLeft#1b03f006 peer:Neritelik = Satakip;

channelParticipantsRecent#de3f3c79 = Segibag;
channelParticipantsAdmins#b4608969 = Segibag;
channelParticipantsKicked#a3b54985 q:string = Segibag;
channelParticipantsBots#b0d1865b = Segibag;
channelParticipantsBanned#1427a5e1 q:string = Segibag;
channelParticipantsSearch#656ac4b q:string = Segibag;
channelParticipantsContacts#bb6ae88d q:string = Segibag;
channelParticipantsMentions#e04b5ceb flags:# q:flags.0?string top_msg_id:flags.1?int = Segibag;

channels.channelParticipants#9ab0feaf count:int participants:Vector<Satakip> chats:Vector<Muguzevi> users:Vector<Peranupu> = channels.Pevapamu;
channels.channelParticipantsNotModified#f0173fe9 = channels.Pevapamu;

channels.channelParticipant#dfb80317 participant:Satakip chats:Vector<Muguzevi> users:Vector<Peranupu> = channels.Dufase;

help.termsOfService#780a0310 flags:# popup:flags.0?true id:Kafagu text:string entities:Vector<Paruzofur> min_age_confirm:flags.1?int = help.Vikuko;

messages.savedGifsNotModified#e8025ca2 = messages.Nifafiz;
messages.savedGifs#84a02a0d hash:long gifs:Vector<Lasumiro> = messages.Nifafiz;

inputBotInlineMessageMediaAuto#3380c786 flags:# invert_media:flags.3?true message:string entities:flags.1?Vector<Paruzofur> reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageText#3dcd7a87 flags:# no_webpage:flags.0?true invert_media:flags.3?true message:string entities:flags.1?Vector<Paruzofur> reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageMediaGeo#96929a85 flags:# geo_point:Rosizi heading:flags.0?int period:flags.1?int proximity_notification_radius:flags.3?int reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageMediaVenue#417bbf11 flags:# geo_point:Rosizi title:string address:string provider:string venue_id:string venue_type:string reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageMediaContact#a6edbffd flags:# phone_number:string first_name:string last_name:string vcard:string reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageGame#4b425864 flags:# reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageMediaInvoice#d7e78225 flags:# title:string description:string photo:flags.0?Lovenuv invoice:Foronefi payload:bytes provider:string provider_data:Kafagu reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageMediaWebPage#bddcc510 flags:# invert_media:flags.3?true force_large_media:flags.4?true force_small_media:flags.5?true optional:flags.6?true message:string entities:flags.1?Vector<Paruzofur> url:string reply_markup:flags.2?Dudipe = Kapodos;
inputBotInlineMessageRichMessage#b43df56c flags:# reply_markup:flags.2?Dudipe rich_message:Tivavoba = Kapodos;
inputBotInlineMessageWidget#f597a3f0 flags:# allow_queries:flags.0?true shared_widget:flags.1?true invert_media:flags.6?true width:int height:int html:string public_data:flags.2?string chat_data:flags.3?string reply_markup:flags.4?Dudipe message:string entities:flags.5?Vector<Paruzofur> = Kapodos;
inputBotInlineMessageWidgetId#fe8b792b flags:# invert_media:flags.3?true widget_id:long chat_data:flags.0?string reply_markup:flags.1?Dudipe message:string entities:flags.2?Vector<Paruzofur> = Kapodos;

inputBotInlineResult#88bf9319 flags:# id:string type:string title:flags.1?string description:flags.2?string url:flags.3?string thumb:flags.4?Lovenuv content:flags.5?Lovenuv send_message:Kapodos = Kizorip;
inputBotInlineResultPhoto#a8d864a7 id:string type:string photo:Sosusosid send_message:Kapodos = Kizorip;
inputBotInlineResultDocument#fff8fdc4 flags:# id:string type:string title:flags.1?string description:flags.2?string document:Zimutar send_message:Kapodos = Kizorip;
inputBotInlineResultGame#4fa417f2 id:string short_name:string send_message:Kapodos = Kizorip;

botInlineMessageMediaAuto#764cf810 flags:# invert_media:flags.3?true message:string entities:flags.1?Vector<Paruzofur> reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageText#8c7f65e2 flags:# no_webpage:flags.0?true invert_media:flags.3?true message:string entities:flags.1?Vector<Paruzofur> reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageMediaGeo#51846fd flags:# geo:Zibimagev heading:flags.0?int period:flags.1?int proximity_notification_radius:flags.3?int reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageMediaVenue#8a86659c flags:# geo:Zibimagev title:string address:string provider:string venue_id:string venue_type:string reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageMediaContact#18d1cdc2 flags:# phone_number:string first_name:string last_name:string vcard:string reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageMediaInvoice#354a9b09 flags:# shipping_address_requested:flags.1?true test:flags.3?true title:string description:string photo:flags.0?Makukiz currency:string total_amount:long reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageMediaWebPage#809ad9a6 flags:# invert_media:flags.3?true force_large_media:flags.4?true force_small_media:flags.5?true manual:flags.7?true safe:flags.8?true message:string entities:flags.1?Vector<Paruzofur> url:string reply_markup:flags.2?Dudipe = Sisivir;
botInlineMessageRichMessage#a617e7b flags:# reply_markup:flags.2?Dudipe rich_message:Tifelu = Sisivir;
botInlineMessageWidget#baa17834 flags:# invert_media:flags.5?true width:int height:int payload:bytes public_data:flags.0?string public_data_hash:flags.0?long chat_data:flags.1?string reply_markup:flags.2?Dudipe widget_id:flags.3?long message:string entities:flags.4?Vector<Paruzofur> = Sisivir;

botInlineResult#11965f3a flags:# id:string type:string title:flags.1?string description:flags.2?string url:flags.3?string thumb:flags.4?Makukiz content:flags.5?Makukiz send_message:Sisivir = Legefa;
botInlineMediaResult#17db940b flags:# id:string type:string photo:flags.0?Potekusa document:flags.1?Lasumiro title:flags.2?string description:flags.3?string send_message:Sisivir = Legefa;

messages.botResults#e021f2f6 flags:# gallery:flags.0?true query_id:long next_offset:flags.1?string switch_pm:flags.2?Durubit switch_webview:flags.3?Davisa results:Vector<Legefa> cache_time:int users:Vector<Peranupu> = messages.Disabino;

exportedMessageLink#5dab1af4 link:string html:string = Zulini;

messageFwdHeader#4e4df4bb flags:# imported:flags.7?true saved_out:flags.11?true from_id:flags.0?Neritelik from_name:flags.5?string date:int channel_post:flags.2?int post_author:flags.3?string saved_from_peer:flags.4?Neritelik saved_from_msg_id:flags.4?int saved_from_id:flags.8?Neritelik saved_from_name:flags.9?string saved_date:flags.10?int psa_type:flags.6?string = Togadapof;

auth.codeTypeSms#72a3158c = auth.Lupave;
auth.codeTypeCall#741cd3e3 = auth.Lupave;
auth.codeTypeFlashCall#226ccefb = auth.Lupave;
auth.codeTypeMissedCall#d61ad6ee = auth.Lupave;
auth.codeTypeFragmentSms#6ed998c = auth.Lupave;

auth.sentCodeTypeApp#3dbb5986 length:int = auth.Nozovop;
auth.sentCodeTypeSms#c000bba2 length:int = auth.Nozovop;
auth.sentCodeTypeCall#5353e5a7 length:int = auth.Nozovop;
auth.sentCodeTypeFlashCall#ab03c6d9 pattern:string = auth.Nozovop;
auth.sentCodeTypeMissedCall#82006484 prefix:string length:int = auth.Nozovop;
auth.sentCodeTypeEmailCode#f450f59b flags:# apple_signin_allowed:flags.0?true google_signin_allowed:flags.1?true email_pattern:string length:int reset_available_period:flags.3?int reset_pending_date:flags.4?int = auth.Nozovop;
auth.sentCodeTypeSetUpEmailRequired#a5491dea flags:# apple_signin_allowed:flags.0?true google_signin_allowed:flags.1?true = auth.Nozovop;
auth.sentCodeTypeFragmentSms#d9565c39 url:string length:int = auth.Nozovop;
auth.sentCodeTypeFirebaseSms#9fd736 flags:# nonce:flags.0?bytes play_integrity_project_id:flags.2?long play_integrity_nonce:flags.2?bytes receipt:flags.1?string push_timeout:flags.1?int length:int = auth.Nozovop;
auth.sentCodeTypeSmsWord#a416ac81 flags:# beginning:flags.0?string = auth.Nozovop;
auth.sentCodeTypeSmsPhrase#b37794af flags:# beginning:flags.0?string = auth.Nozovop;

messages.botCallbackAnswer#36585ea4 flags:# alert:flags.1?true has_url:flags.3?true native_ui:flags.4?true message:flags.0?string url:flags.2?string cache_time:int = messages.Motireg;

messages.messageEditData#26b5dde6 flags:# caption:flags.0?true = messages.Nedezub;

inputBotInlineMessageID#890c3d89 dc_id:int id:long access_hash:long = Gumeris;
inputBotInlineMessageID64#b6d915d7 dc_id:int owner_id:long id:int access_hash:long = Gumeris;

inlineBotSwitchPM#3c20629f text:string start_param:string = Durubit;

messages.peerDialogs#3371c354 dialogs:Vector<Zonivor> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> state:updates.Fozalud = messages.Mutuvipa;

topPeer#edcdc05b peer:Neritelik rating:double = Bezugebuv;

topPeerCategoryBotsPM#ab661b5b = Gugofulu;
topPeerCategoryBotsInline#148677e2 = Gugofulu;
topPeerCategoryCorrespondents#637b7ed = Gugofulu;
topPeerCategoryGroups#bd17a14a = Gugofulu;
topPeerCategoryChannels#161d9628 = Gugofulu;
topPeerCategoryPhoneCalls#1e76a78c = Gugofulu;
topPeerCategoryForwardUsers#a8406ca9 = Gugofulu;
topPeerCategoryForwardChats#fbeec0f0 = Gugofulu;
topPeerCategoryBotsApp#fd9e7bec = Gugofulu;
topPeerCategoryBotsGuestChat#6c24f3dd = Gugofulu;

topPeerCategoryPeers#fb834291 category:Gugofulu count:int peers:Vector<Bezugebuv> = Befufis;

contacts.topPeersNotModified#de266ef5 = contacts.Kurirogu;
contacts.topPeers#70b772a8 categories:Vector<Befufis> chats:Vector<Muguzevi> users:Vector<Peranupu> = contacts.Kurirogu;
contacts.topPeersDisabled#b52c939d = contacts.Kurirogu;

draftMessageEmpty#1b0c841a flags:# date:flags.0?int = Vutirufop;
draftMessage#60fe3294 flags:# no_webpage:flags.1?true invert_media:flags.6?true reply_to:flags.4?Nafinorim message:string entities:flags.3?Vector<Paruzofur> media:flags.5?Lumofufi date:int effect:flags.7?long suggested_post:flags.8?Rugamafu rich_message:flags.9?Tifelu = Vutirufop;

messages.featuredStickersNotModified#c6dc0c66 count:int = messages.Gemebusut;
messages.featuredStickers#be382906 flags:# premium:flags.0?true hash:long count:int sets:Vector<Mirorit> unread:Vector<long> = messages.Gemebusut;

messages.recentStickersNotModified#b17f890 = messages.Disifut;
messages.recentStickers#88d37c56 hash:long packs:Vector<Pukesan> stickers:Vector<Lasumiro> dates:Vector<int> = messages.Disifut;

messages.archivedStickers#4fcba9c8 count:int sets:Vector<Mirorit> = messages.Bilupe;

messages.stickerSetInstallResultSuccess#38641628 = messages.Magarun;
messages.stickerSetInstallResultArchive#35e410a8 sets:Vector<Mirorit> = messages.Magarun;

stickerSetCovered#6410a5d2 set:Gilupeset cover:Lasumiro = Mirorit;
stickerSetMultiCovered#3407e51b set:Gilupeset covers:Vector<Lasumiro> = Mirorit;
stickerSetFullCovered#40d13c0e set:Gilupeset packs:Vector<Pukesan> keywords:Vector<Dasakod> documents:Vector<Lasumiro> = Mirorit;
stickerSetNoCovered#77b15d1c set:Gilupeset = Mirorit;

maskCoords#aed6dbb2 n:int x:double y:double zoom:double = Bidureti;

inputStickeredMediaPhoto#4a992157 id:Sosusosid = Gusumo;
inputStickeredMediaDocument#438865b id:Zimutar = Gusumo;

game#bdf9653b flags:# id:long access_hash:long short_name:string title:string description:string photo:Potekusa document:flags.0?Lasumiro = Didilod;

inputGameID#32c3e77 id:long access_hash:long = Saradevi;
inputGameShortName#c331e80a bot_id:Memumope short_name:string = Saradevi;

highScore#73a379eb pos:int user_id:long score:int = Notuvel;

messages.highScores#9a3bfd99 scores:Vector<Notuvel> users:Vector<Peranupu> = messages.Rupuse;

textEmpty#dc3d824f = Libuza;
textPlain#744694e0 text:string = Libuza;
textBold#6724abc4 text:Libuza = Libuza;
textItalic#d912a59c text:Libuza = Libuza;
textUnderline#c12622c4 text:Libuza = Libuza;
textStrike#9bf8bb95 text:Libuza = Libuza;
textFixed#6c3f19b9 text:Libuza = Libuza;
textUrl#3c2884c1 text:Libuza url:string webpage_id:long = Libuza;
textEmail#de5a0dd6 text:Libuza email:string = Libuza;
textConcat#7e6260d7 texts:Vector<Libuza> = Libuza;
textSubscript#ed6a8504 text:Libuza = Libuza;
textSuperscript#c7fb5e01 text:Libuza = Libuza;
textMarked#34b8621 text:Libuza = Libuza;
textPhone#1ccb966a text:Libuza phone:string = Libuza;
textImage#81ccf4f document_id:long w:int h:int = Libuza;
textAnchor#35553762 text:Libuza name:string = Libuza;
textMath#9d2eac97 source:string = Libuza;
textCustomEmoji#a26156c0 document_id:long alt:string = Libuza;
textSpoiler#4c2a5d62 text:Libuza = Libuza;
textMention#cd24cf44 text:Libuza = Libuza;
textHashtag#519524ea text:Libuza = Libuza;
textBotCommand#2ff29d3 text:Libuza = Libuza;
textCashtag#7b9e1801 text:Libuza = Libuza;
textAutoUrl#ac6a83aa text:Libuza = Libuza;
textAutoEmail#c556a45d text:Libuza = Libuza;
textAutoPhone#24c26789 text:Libuza = Libuza;
textBankCard#b956812d text:Libuza = Libuza;
textMentionName#1a9fbfc text:Libuza user_id:long = Libuza;
textDate#a5b45e2b flags:# relative:flags.0?true short_time:flags.1?true long_time:flags.2?true short_date:flags.3?true long_date:flags.4?true day_of_week:flags.5?true text:Libuza date:int = Libuza;
textDiff#9686cb50 text:Libuza old_text:Libuza = Libuza;
textButton#afc79cd6 flags:# text:Libuza type:Devuritub style:flags.0?Vikovas = Libuza;
textTonAddress#3cd2a36a text:Libuza = Libuza;

pageBlockUnsupported#13567e8a = Bagavuvu;
pageBlockTitle#70abc3fd text:Libuza = Bagavuvu;
pageBlockSubtitle#8ffa9a1f text:Libuza = Bagavuvu;
pageBlockAuthorDate#baafe5e0 author:Libuza published_date:int = Bagavuvu;
pageBlockHeader#bfd064ec text:Libuza = Bagavuvu;
pageBlockSubheader#f12bb6e1 text:Libuza = Bagavuvu;
pageBlockParagraph#467a0766 text:Libuza = Bagavuvu;
pageBlockPreformatted#c070d93e text:Libuza language:string = Bagavuvu;
pageBlockFooter#48870999 text:Libuza = Bagavuvu;
pageBlockDivider#db20b188 = Bagavuvu;
pageBlockAnchor#ce0d37b0 name:string = Bagavuvu;
pageBlockList#e4e88011 items:Vector<Digemob> = Bagavuvu;
pageBlockBlockquote#66d1670b flags:# collapsed:flags.0?true text:Libuza caption:Libuza = Bagavuvu;
pageBlockPullquote#4f4456d3 text:Libuza caption:Libuza = Bagavuvu;
pageBlockPhoto#1759c560 flags:# spoiler:flags.1?true photo_id:long caption:Bolesupun url:flags.0?string webpage_id:flags.0?long = Bagavuvu;
pageBlockVideo#7c8fe7b6 flags:# autoplay:flags.0?true loop:flags.1?true spoiler:flags.2?true video_id:long caption:Bolesupun = Bagavuvu;
pageBlockCover#39f23300 cover:Bagavuvu = Bagavuvu;
pageBlockEmbed#a8718dc5 flags:# full_width:flags.0?true allow_scrolling:flags.3?true url:flags.1?string html:flags.2?string poster_photo_id:flags.4?long w:flags.5?int h:flags.5?int caption:Bolesupun = Bagavuvu;
pageBlockEmbedPost#f259a80b url:string webpage_id:long author_photo_id:long author:string date:int blocks:Vector<Bagavuvu> caption:Bolesupun = Bagavuvu;
pageBlockCollage#65a0fa4d items:Vector<Bagavuvu> caption:Bolesupun = Bagavuvu;
pageBlockSlideshow#31f9590 items:Vector<Bagavuvu> caption:Bolesupun = Bagavuvu;
pageBlockChannel#ef1751b5 channel:Muguzevi = Bagavuvu;
pageBlockAudio#804361ea audio_id:long caption:Bolesupun = Bagavuvu;
pageBlockKicker#1e148390 text:Libuza = Bagavuvu;
pageBlockTable#bf4dea82 flags:# bordered:flags.0?true striped:flags.1?true compact:flags.2?true title:Libuza rows:Vector<Kinita> = Bagavuvu;
pageBlockOrderedList#1fd6f6c1 flags:# reversed:flags.2?true items:Vector<Lavupe> start:flags.0?int type:flags.1?string = Bagavuvu;
pageBlockDetails#76768bed flags:# open:flags.0?true blocks:Vector<Bagavuvu> title:Libuza = Bagavuvu;
pageBlockRelatedArticles#16115a96 title:Libuza articles:Vector<Kifizevav> = Bagavuvu;
pageBlockMap#a44f3ef6 geo:Zibimagev zoom:int w:int h:int caption:Bolesupun = Bagavuvu;
pageBlockHeading1#baff072f text:Libuza = Bagavuvu;
pageBlockHeading2#96b2aec text:Libuza = Bagavuvu;
pageBlockHeading3#67e731ad text:Libuza = Bagavuvu;
pageBlockHeading4#b532772b text:Libuza = Bagavuvu;
pageBlockHeading5#dbbe6c6a text:Libuza = Bagavuvu;
pageBlockHeading6#682a41a9 text:Libuza = Bagavuvu;
pageBlockMath#59080c20 source:string = Bagavuvu;
pageBlockThinking#3c29a3e2 text:Libuza = Bagavuvu;
inputPageBlockMap#574b617f geo:Rosizi zoom:int w:int h:int caption:Bolesupun = Bagavuvu;
pageBlockBlockquoteBlocks#e6e47c4 blocks:Vector<Bagavuvu> caption:Libuza = Bagavuvu;
pageBlockButtonRow#6d640318 flags:# align_left:flags.0?true align_center:flags.1?true align_right:flags.2?true buttons:Vector<Dafibinud> = Bagavuvu;
pageBlockDocument#38fa3ba3 document_id:long caption:Bolesupun = Bagavuvu;

phoneCallDiscardReasonMissed#85e42301 = Vezapad;
phoneCallDiscardReasonDisconnect#e095c1a0 = Vezapad;
phoneCallDiscardReasonHangup#57adc690 = Vezapad;
phoneCallDiscardReasonBusy#faf7e8c9 = Vezapad;
phoneCallDiscardReasonMigrateConferenceCall#9fbbf1f7 slug:string = Vezapad;

dataJSON#7d748d04 data:string = Kafagu;

labeledPrice#cb296bf8 label:string amount:long = Pufagepog;

invoice#49ee584 flags:# test:flags.0?true name_requested:flags.1?true phone_requested:flags.2?true email_requested:flags.3?true shipping_address_requested:flags.4?true flexible:flags.5?true phone_to_provider:flags.6?true email_to_provider:flags.7?true recurring:flags.9?true currency:string prices:Vector<Pufagepog> max_tip_amount:flags.8?long suggested_tip_amounts:flags.8?Vector<long> terms_url:flags.10?string subscription_period:flags.11?int = Foronefi;

paymentCharge#ea02c27e id:string provider_charge_id:string = Denokak;

postAddress#1e8caaeb street_line1:string street_line2:string city:string state:string country_iso2:string post_code:string = Gisodege;

paymentRequestedInfo#909c3f94 flags:# name:flags.0?string phone:flags.1?string email:flags.2?string shipping_address:flags.3?Gisodege = Ralinez;

paymentSavedCredentialsCard#cdc27a1f id:string title:string = Feromu;

webDocument#1c570ed1 url:string access_hash:long size:int mime_type:string attributes:Vector<Bapiru> = Makukiz;
webDocumentNoProxy#f9c8bcc6 url:string size:int mime_type:string attributes:Vector<Bapiru> = Makukiz;

inputWebDocument#9bed434d url:string size:int mime_type:string attributes:Vector<Bapiru> = Lovenuv;

inputWebFileLocation#c239d686 url:string access_hash:long = Fevesek;
inputWebFileGeoPointLocation#9f2221c9 geo_point:Rosizi access_hash:long w:int h:int zoom:int scale:int = Fevesek;
inputWebFileAudioAlbumThumbLocation#f46fe924 flags:# small:flags.2?true document:flags.0?Zimutar title:flags.1?string performer:flags.1?string = Fevesek;

upload.webFile#21e753bc size:int mime_type:string file_type:storage.Bobira mtime:int bytes:bytes = upload.Sugurenak;

payments.paymentForm#a0058751 flags:# can_save_credentials:flags.2?true password_missing:flags.3?true form_id:long bot_id:long title:string description:string photo:flags.5?Makukiz invoice:Foronefi provider_id:long url:string native_provider:flags.4?string native_params:flags.4?Kafagu additional_methods:flags.6?Vector<Pufuto> saved_info:flags.0?Ralinez saved_credentials:flags.1?Vector<Feromu> users:Vector<Peranupu> = payments.Zilurif;
payments.paymentFormStars#7bf6b15c flags:# form_id:long bot_id:long title:string description:string photo:flags.5?Makukiz invoice:Foronefi users:Vector<Peranupu> = payments.Zilurif;
payments.paymentFormStarGift#b425cfe1 form_id:long invoice:Foronefi = payments.Zilurif;

payments.validatedRequestedInfo#d1451883 flags:# id:flags.0?string shipping_options:flags.1?Vector<Repadadus> = payments.Malekesi;

payments.paymentResult#4e5f810d updates:Satiri = payments.Legamu;
payments.paymentVerificationNeeded#d8411139 url:string = payments.Legamu;

payments.paymentReceipt#70c4fe03 flags:# date:int bot_id:long provider_id:long title:string description:string photo:flags.2?Makukiz invoice:Foronefi info:flags.0?Ralinez shipping:flags.1?Repadadus tip_amount:flags.3?long currency:string total_amount:long credentials_title:string users:Vector<Peranupu> = payments.Rapebimot;
payments.paymentReceiptStars#dabbf83a flags:# date:int bot_id:long title:string description:string photo:flags.2?Makukiz invoice:Foronefi currency:string total_amount:long transaction_id:string users:Vector<Peranupu> = payments.Rapebimot;

payments.savedInfo#fb8fe43c flags:# has_saved_credentials:flags.1?true saved_info:flags.0?Ralinez = payments.Sidovub;

inputPaymentCredentialsSaved#c10eb2cf id:string tmp_password:bytes = Dimamili;
inputPaymentCredentials#3417d728 flags:# save:flags.0?true data:Kafagu = Dimamili;
inputPaymentCredentialsApplePay#aa1c39f payment_data:Kafagu = Dimamili;
inputPaymentCredentialsGooglePay#8ac32801 payment_token:Kafagu = Dimamili;

account.tmpPassword#db64fd34 tmp_password:bytes valid_until:int = account.Difireza;

shippingOption#b6213cdf id:string title:string prices:Vector<Pufagepog> = Repadadus;

inputStickerSetItem#32da9e9c flags:# document:Zimutar emoji:string mask_coords:flags.0?Bidureti keywords:flags.1?string = Poliriro;

inputPhoneCall#1e36fded id:long access_hash:long = Kalasabim;

phoneCallEmpty#5366c915 id:long = Darisen;
phoneCallWaiting#c5226f17 flags:# video:flags.6?true id:long access_hash:long date:int admin_id:long participant_id:long protocol:Bupenub receive_date:flags.0?int = Darisen;
phoneCallRequested#14b0ed0c flags:# video:flags.6?true id:long access_hash:long date:int admin_id:long participant_id:long g_a_hash:bytes protocol:Bupenub = Darisen;
phoneCallAccepted#3660c311 flags:# video:flags.6?true id:long access_hash:long date:int admin_id:long participant_id:long g_b:bytes protocol:Bupenub = Darisen;
phoneCall#30535af5 flags:# p2p_allowed:flags.5?true video:flags.6?true conference_supported:flags.8?true id:long access_hash:long date:int admin_id:long participant_id:long g_a_or_b:bytes key_fingerprint:long protocol:Bupenub connections:Vector<Nezele> start_date:int custom_parameters:flags.7?Kafagu = Darisen;
phoneCallDiscarded#50ca4de1 flags:# need_rating:flags.2?true need_debug:flags.3?true video:flags.6?true id:long reason:flags.0?Vezapad duration:flags.1?int = Darisen;

phoneConnection#9cc123c7 flags:# tcp:flags.0?true id:long ip:string ipv6:string port:int peer_tag:bytes = Nezele;
phoneConnectionWebrtc#635fe375 flags:# turn:flags.0?true stun:flags.1?true id:long ip:string ipv6:string port:int username:string password:string = Nezele;

phoneCallProtocol#fc878fc8 flags:# udp_p2p:flags.0?true udp_reflector:flags.1?true min_layer:int max_layer:int library_versions:Vector<string> = Bupenub;

phone.phoneCall#ec82e140 phone_call:Darisen users:Vector<Peranupu> = phone.Beramobag;

upload.cdnFileReuploadNeeded#eea8e46e request_token:bytes = upload.Tifober;
upload.cdnFile#a99fca4f bytes:bytes = upload.Tifober;

cdnPublicKey#c982eaba dc_id:int public_key:string = Gobibivad;

cdnConfig#5725e40a public_keys:Vector<Gobibivad> = Tubebu;

langPackString#cad181f6 key:string value:string = Lupoka;
langPackStringPluralized#6c47ac9f flags:# key:string zero_value:flags.0?string one_value:flags.1?string two_value:flags.2?string few_value:flags.3?string many_value:flags.4?string other_value:string = Lupoka;
langPackStringDeleted#2979eeb2 key:string = Lupoka;

langPackDifference#f385c1f6 lang_code:string from_version:int version:int strings:Vector<Lupoka> = Fumesevum;

langPackLanguage#eeca5ce3 flags:# official:flags.0?true rtl:flags.2?true beta:flags.3?true name:string native_name:string lang_code:string base_lang_code:flags.1?string plural_code:string strings_count:int translated_count:int translations_url:string = Piketep;

channelAdminLogEventActionChangeTitle#e6dfb825 prev_value:string new_value:string = Gusoke;
channelAdminLogEventActionChangeAbout#55188a2e prev_value:string new_value:string = Gusoke;
channelAdminLogEventActionChangeUsername#6a4afc38 prev_value:string new_value:string = Gusoke;
channelAdminLogEventActionChangePhoto#434bd2af prev_photo:Potekusa new_photo:Potekusa = Gusoke;
channelAdminLogEventActionToggleInvites#1b7907ae new_value:Bool = Gusoke;
channelAdminLogEventActionToggleSignatures#26ae0971 new_value:Bool = Gusoke;
channelAdminLogEventActionUpdatePinned#e9e82c18 message:Lozavezu = Gusoke;
channelAdminLogEventActionEditMessage#709b2405 prev_message:Lozavezu new_message:Lozavezu = Gusoke;
channelAdminLogEventActionDeleteMessage#42e047bb message:Lozavezu = Gusoke;
channelAdminLogEventActionParticipantJoin#183040d3 = Gusoke;
channelAdminLogEventActionParticipantLeave#f89777f2 = Gusoke;
channelAdminLogEventActionParticipantInvite#e31c34d8 participant:Satakip = Gusoke;
channelAdminLogEventActionParticipantToggleBan#e6d83d7e prev_participant:Satakip new_participant:Satakip = Gusoke;
channelAdminLogEventActionParticipantToggleAdmin#d5676710 prev_participant:Satakip new_participant:Satakip = Gusoke;
channelAdminLogEventActionChangeStickerSet#b1c3caa7 prev_stickerset:Fifare new_stickerset:Fifare = Gusoke;
channelAdminLogEventActionTogglePreHistoryHidden#5f5c95f1 new_value:Bool = Gusoke;
channelAdminLogEventActionDefaultBannedRights#2df5fc0a prev_banned_rights:Kenosemop new_banned_rights:Kenosemop = Gusoke;
channelAdminLogEventActionStopPoll#8f079643 message:Lozavezu = Gusoke;
channelAdminLogEventActionChangeLinkedChat#50c7ac8 prev_value:long new_value:long = Gusoke;
channelAdminLogEventActionChangeLocation#e6b76ae prev_value:Nizotofi new_value:Nizotofi = Gusoke;
channelAdminLogEventActionToggleSlowMode#53909779 prev_value:int new_value:int = Gusoke;
channelAdminLogEventActionStartGroupCall#23209745 call:Dazesi = Gusoke;
channelAdminLogEventActionDiscardGroupCall#db9f9140 call:Dazesi = Gusoke;
channelAdminLogEventActionParticipantMute#f92424d2 participant:Tisofir = Gusoke;
channelAdminLogEventActionParticipantUnmute#e64429c0 participant:Tisofir = Gusoke;
channelAdminLogEventActionToggleGroupCallSetting#56d6a247 join_muted:Bool = Gusoke;
channelAdminLogEventActionParticipantJoinByInvite#fe9fc158 flags:# via_chatlist:flags.0?true invite:Duduli = Gusoke;
channelAdminLogEventActionExportedInviteDelete#5a50fca4 invite:Duduli = Gusoke;
channelAdminLogEventActionExportedInviteRevoke#410a134e invite:Duduli = Gusoke;
channelAdminLogEventActionExportedInviteEdit#e90ebb59 prev_invite:Duduli new_invite:Duduli = Gusoke;
channelAdminLogEventActionParticipantVolume#3e7f6847 participant:Tisofir = Gusoke;
channelAdminLogEventActionChangeHistoryTTL#6e941a38 prev_value:int new_value:int = Gusoke;
channelAdminLogEventActionParticipantJoinByRequest#afb6144a invite:Duduli approved_by:long = Gusoke;
channelAdminLogEventActionToggleNoForwards#cb2ac766 new_value:Bool = Gusoke;
channelAdminLogEventActionSendMessage#278f2868 message:Lozavezu = Gusoke;
channelAdminLogEventActionChangeAvailableReactions#be4e0ef8 prev_value:Firelan new_value:Firelan = Gusoke;
channelAdminLogEventActionChangeUsernames#f04fb3a9 prev_value:Vector<string> new_value:Vector<string> = Gusoke;
channelAdminLogEventActionToggleForum#2cc6383 new_value:Bool = Gusoke;
channelAdminLogEventActionCreateTopic#58707d28 topic:Norupa = Gusoke;
channelAdminLogEventActionEditTopic#f06fe208 prev_topic:Norupa new_topic:Norupa = Gusoke;
channelAdminLogEventActionDeleteTopic#ae168909 topic:Norupa = Gusoke;
channelAdminLogEventActionPinTopic#5d8d353b flags:# prev_topic:flags.0?Norupa new_topic:flags.1?Norupa = Gusoke;
channelAdminLogEventActionToggleAntiSpam#64f36dfc new_value:Bool = Gusoke;
channelAdminLogEventActionChangePeerColor#5796e780 prev_value:Rurariguf new_value:Rurariguf = Gusoke;
channelAdminLogEventActionChangeProfilePeerColor#5e477b25 prev_value:Rurariguf new_value:Rurariguf = Gusoke;
channelAdminLogEventActionChangeWallpaper#31bb5d52 prev_value:Gesudevu new_value:Gesudevu = Gusoke;
channelAdminLogEventActionChangeEmojiStatus#3ea9feb1 prev_value:Pivutop new_value:Pivutop = Gusoke;
channelAdminLogEventActionChangeEmojiStickerSet#46d840ab prev_stickerset:Fifare new_stickerset:Fifare = Gusoke;
channelAdminLogEventActionToggleSignatureProfiles#60a79c79 new_value:Bool = Gusoke;
channelAdminLogEventActionParticipantSubExtend#64642db3 prev_participant:Satakip new_participant:Satakip = Gusoke;
channelAdminLogEventActionToggleAutotranslation#c517f77e new_value:Bool = Gusoke;
channelAdminLogEventActionParticipantEditRank#5806b4ec user_id:long prev_rank:string new_rank:string = Gusoke;

channelAdminLogEvent#1fad68cd id:long date:int user_id:long action:Gusoke = Kigudukap;

channels.adminLogResults#ed8af74d events:Vector<Kigudukap> chats:Vector<Muguzevi> users:Vector<Peranupu> = channels.Tagupanem;

channelAdminLogEventsFilter#ea107ae4 flags:# join:flags.0?true leave:flags.1?true invite:flags.2?true ban:flags.3?true unban:flags.4?true kick:flags.5?true unkick:flags.6?true promote:flags.7?true demote:flags.8?true info:flags.9?true settings:flags.10?true pinned:flags.11?true edit:flags.12?true delete:flags.13?true group_call:flags.14?true invites:flags.15?true send:flags.16?true forums:flags.17?true sub_extend:flags.18?true edit_rank:flags.19?true = Tofadev;

popularContact#5ce14175 client_id:long importers:int = Falivod;

messages.favedStickersNotModified#9e8fa6d3 = messages.Vezoga;
messages.favedStickers#2cb51097 hash:long packs:Vector<Pukesan> stickers:Vector<Lasumiro> = messages.Vezoga;

recentMeUrlUnknown#46e1d13d url:string = Faboga;
recentMeUrlUser#b92c09e2 url:string user_id:long = Faboga;
recentMeUrlChat#b2da71d2 url:string chat_id:long = Faboga;
recentMeUrlChatInvite#eb49081d url:string chat_invite:Sivere = Faboga;
recentMeUrlStickerSet#bc0a57dc url:string set:Mirorit = Faboga;

help.recentMeUrls#e0310d7 urls:Vector<Faboga> chats:Vector<Muguzevi> users:Vector<Peranupu> = help.Sefusabo;

inputSingleMedia#1cc6e91f flags:# media:Lumofufi random_id:long message:string entities:flags.0?Vector<Paruzofur> = Gufapon;

webAuthorization#a6f8f452 hash:long bot_id:long domain:string browser:string platform:string date_created:int date_active:int ip:string region:string = Sonofebam;

account.webAuthorizations#ed56c9fc authorizations:Vector<Sonofebam> users:Vector<Peranupu> = account.Loparena;

inputMessageID#a676a322 id:int = Pemazo;
inputMessageReplyTo#bad88395 id:int = Pemazo;
inputMessagePinned#86872538 = Pemazo;
inputMessageCallbackQuery#acfa1a7e id:int query_id:long = Pemazo;

inputDialogPeer#fcaafeb7 peer:Gobodo = Tataduki;
inputDialogPeerFolder#64600527 folder_id:int = Tataduki;
inputDialogPeerCommunity#69ef72c4 community:Makonavif = Tataduki;

dialogPeer#e56dbf05 peer:Neritelik = Bavisovub;
dialogPeerFolder#514519e2 folder_id:int = Bavisovub;
dialogPeerCommunity#2f65c8e4 community_id:long = Bavisovub;

messages.foundStickerSetsNotModified#d54b65d = messages.Potava;
messages.foundStickerSets#8af09dd2 hash:long sets:Vector<Mirorit> = messages.Potava;

fileHash#f39b035c offset:long limit:int hash:bytes = Daruger;

inputClientProxy#75588b3f address:string port:int = Pumezal;

help.termsOfServiceUpdateEmpty#e3309f7f expires:int = help.Pemevo;
help.termsOfServiceUpdate#28ecf961 expires:int terms_of_service:help.Vikuko = help.Pemevo;

inputSecureFileUploaded#3334b0f0 id:long parts:int md5_checksum:string file_hash:bytes secret:bytes = Pofugede;
inputSecureFile#5367e5be id:long access_hash:long = Pofugede;

secureFileEmpty#64199744 = Girone;
secureFile#7d09c27e id:long access_hash:long size:long dc_id:int date:int file_hash:bytes secret:bytes = Girone;

secureData#8aeabec3 data:bytes data_hash:bytes secret:bytes = Siranaz;

securePlainPhone#7d6099dd phone:string = Guzago;
securePlainEmail#21ec5a5f email:string = Guzago;

secureValueTypePersonalDetails#9d2a81e3 = Vizisem;
secureValueTypePassport#3dac6a00 = Vizisem;
secureValueTypeDriverLicense#6e425c4 = Vizisem;
secureValueTypeIdentityCard#a0d0744b = Vizisem;
secureValueTypeInternalPassport#99a48f23 = Vizisem;
secureValueTypeAddress#cbe31e26 = Vizisem;
secureValueTypeUtilityBill#fc36954e = Vizisem;
secureValueTypeBankStatement#89137c0d = Vizisem;
secureValueTypeRentalAgreement#8b883488 = Vizisem;
secureValueTypePassportRegistration#99e3806a = Vizisem;
secureValueTypeTemporaryRegistration#ea02ec33 = Vizisem;
secureValueTypePhone#b320aadb = Vizisem;
secureValueTypeEmail#8e3ca7ee = Vizisem;

secureValue#187fa0ca flags:# type:Vizisem data:flags.0?Siranaz front_side:flags.1?Girone reverse_side:flags.2?Girone selfie:flags.3?Girone translation:flags.6?Vector<Girone> files:flags.4?Vector<Girone> plain_data:flags.5?Guzago hash:bytes = Bumasade;

inputSecureValue#db21d0a7 flags:# type:Vizisem data:flags.0?Siranaz front_side:flags.1?Pofugede reverse_side:flags.2?Pofugede selfie:flags.3?Pofugede translation:flags.6?Vector<Pofugede> files:flags.4?Vector<Pofugede> plain_data:flags.5?Guzago = Numipuriv;

secureValueHash#ed1ecdb0 type:Vizisem hash:bytes = Pebapa;

secureValueErrorData#e8a40bd9 type:Vizisem data_hash:bytes field:string text:string = Vigokatez;
secureValueErrorFrontSide#be3dfa type:Vizisem file_hash:bytes text:string = Vigokatez;
secureValueErrorReverseSide#868a2aa5 type:Vizisem file_hash:bytes text:string = Vigokatez;
secureValueErrorSelfie#e537ced6 type:Vizisem file_hash:bytes text:string = Vigokatez;
secureValueErrorFile#7a700873 type:Vizisem file_hash:bytes text:string = Vigokatez;
secureValueErrorFiles#666220e9 type:Vizisem file_hash:Vector<bytes> text:string = Vigokatez;
secureValueError#869d758f type:Vizisem hash:bytes text:string = Vigokatez;
secureValueErrorTranslationFile#a1144770 type:Vizisem file_hash:bytes text:string = Vigokatez;
secureValueErrorTranslationFiles#34636dd8 type:Vizisem file_hash:Vector<bytes> text:string = Vigokatez;

secureCredentialsEncrypted#33f0ea47 data:bytes hash:bytes secret:bytes = Zirove;

account.authorizationForm#ad2e1cd8 flags:# required_types:Vector<Bumimuto> values:Vector<Bumasade> errors:Vector<Vigokatez> users:Vector<Peranupu> privacy_policy_url:flags.0?string = account.Relozovo;

account.sentEmailCode#811f854f email_pattern:string length:int = account.Sopefu;

help.deepLinkInfoEmpty#66afa166 = help.Piveto;
help.deepLinkInfo#6a4ee832 flags:# update_app:flags.0?true message:string entities:flags.1?Vector<Paruzofur> = help.Piveto;

savedPhoneContact#1142bd56 phone:string first_name:string last_name:string date:int = Damesuva;

account.takeout#4dba4501 id:long = account.Salafu;

passwordKdfAlgoUnknown#d45ab096 = Kolumal;
passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow#3a912d4a salt1:bytes salt2:bytes g:int p:bytes = Kolumal;

securePasswordKdfAlgoUnknown#4a8537 = Nilini;
securePasswordKdfAlgoPBKDF2HMACSHA512iter100000#bbf2dda0 salt:bytes = Nilini;
securePasswordKdfAlgoSHA512#86471d92 salt:bytes = Nilini;

secureSecretSettings#1527bcac secure_algo:Nilini secure_secret:bytes secure_secret_id:long = Reziturod;

inputCheckPasswordEmpty#9880f658 = Vorezam;
inputCheckPasswordSRP#d27ff082 srp_id:long A:bytes M1:bytes = Vorezam;

secureRequiredType#829d99da flags:# native_names:flags.0?true selfie_required:flags.1?true translation_required:flags.2?true type:Vizisem = Bumimuto;
secureRequiredTypeOneOf#27477b4 types:Vector<Bumimuto> = Bumimuto;

help.passportConfigNotModified#bfb9f457 = help.Bokemev;
help.passportConfig#a098d6af hash:int countries_langs:Kafagu = help.Bokemev;

inputAppEvent#1d1b1245 time:double type:string peer:long data:Subaloloz = Rubudu;

jsonObjectValue#c0de1bd9 key:string value:Subaloloz = Daredezam;

jsonNull#3f6d7b68 = Subaloloz;
jsonBool#c7345e6a value:Bool = Subaloloz;
jsonNumber#2be0dfa4 value:double = Subaloloz;
jsonString#b71e767a value:string = Subaloloz;
jsonArray#f7444763 value:Vector<Subaloloz> = Subaloloz;
jsonObject#99c1d49d value:Vector<Daredezam> = Subaloloz;

pageTableCell#34566b6a flags:# header:flags.0?true align_center:flags.3?true align_right:flags.4?true valign_middle:flags.5?true valign_bottom:flags.6?true text:flags.7?Libuza colspan:flags.1?int rowspan:flags.2?int = Tamalute;

pageTableRow#e0c0c5e5 cells:Vector<Tamalute> = Kinita;

pageCaption#6f747657 text:Libuza credit:Libuza = Bolesupun;

pageListItemText#2f58683c flags:# checkbox:flags.0?true checked:flags.1?true text:Libuza = Digemob;
pageListItemBlocks#63ca67aa flags:# checkbox:flags.0?true checked:flags.1?true blocks:Vector<Bagavuvu> = Digemob;

pageListOrderedItemText#15031189 flags:# checkbox:flags.0?true checked:flags.1?true num:flags.2?string text:Libuza value:flags.3?int type:flags.4?string = Lavupe;
pageListOrderedItemBlocks#8ff2d5f0 flags:# checkbox:flags.0?true checked:flags.1?true num:flags.2?string blocks:Vector<Bagavuvu> value:flags.3?int type:flags.4?string = Lavupe;

pageRelatedArticle#b390dc08 flags:# url:string webpage_id:long title:flags.0?string description:flags.1?string photo_id:flags.2?long author:flags.3?string published_date:flags.4?int = Kifizevav;

page#98657f0d flags:# part:flags.0?true rtl:flags.1?true v2:flags.2?true url:string blocks:Vector<Bagavuvu> photos:Vector<Potekusa> documents:Vector<Lasumiro> views:flags.3?int = Dakisu;

help.supportName#8c05f1c9 name:string = help.Raraki;

help.userInfoEmpty#f3ae2eed = help.Benitemo;
help.userInfo#1eb3758 message:string entities:Vector<Paruzofur> author:string date:int = help.Benitemo;

pollAnswer#4b7d786a flags:# text:Norebap option:bytes media:flags.0?Nugapebes added_by:flags.1?Neritelik date:flags.1?int = Vepelid;
inputPollAnswer#199fed96 flags:# text:Norebap media:flags.0?Lumofufi = Vepelid;

poll#966e2dbf id:long flags:# closed:flags.0?true public_voters:flags.1?true multiple_choice:flags.2?true quiz:flags.3?true open_answers:flags.6?true revoting_disabled:flags.7?true shuffle_answers:flags.8?true hide_results_until_close:flags.9?true creator:flags.10?true subscribers_only:flags.11?true question:Norebap answers:Vector<Vepelid> close_period:flags.4?int close_date:flags.5?int countries_iso2:flags.12?Vector<string> hash:long = Kalada;

pollAnswerVoters#3645230a flags:# chosen:flags.0?true correct:flags.1?true option:bytes voters:flags.2?int recent_voters:flags.2?Vector<Neritelik> = Fodizum;

pollResults#ba7bb15e flags:# min:flags.0?true has_unread_votes:flags.6?true can_view_stats:flags.7?true results:flags.1?Vector<Fodizum> total_voters:flags.2?int recent_voters:flags.3?Vector<Neritelik> solution:flags.4?string solution_entities:flags.4?Vector<Paruzofur> solution_media:flags.5?Nugapebes = Vetatasit;

chatOnlines#f041e250 onlines:int = Lisudi;

statsURL#47a971e0 url:string = Fevebibit;

chatAdminRights#5fb224d5 flags:# change_info:flags.0?true post_messages:flags.1?true edit_messages:flags.2?true delete_messages:flags.3?true ban_users:flags.4?true invite_users:flags.5?true pin_messages:flags.7?true add_admins:flags.9?true anonymous:flags.10?true manage_call:flags.11?true other:flags.12?true manage_topics:flags.13?true post_stories:flags.14?true edit_stories:flags.15?true delete_stories:flags.16?true manage_direct_messages:flags.17?true manage_ranks:flags.18?true manage_linked_peers:flags.19?true manage_welcome_messages:flags.20?true = Pukerasof;

chatBannedRights#9f120418 flags:# view_messages:flags.0?true send_messages:flags.1?true send_media:flags.2?true send_stickers:flags.3?true send_gifs:flags.4?true send_games:flags.5?true send_inline:flags.6?true embed_links:flags.7?true send_polls:flags.8?true change_info:flags.10?true invite_users:flags.15?true pin_messages:flags.17?true manage_topics:flags.18?true send_photos:flags.19?true send_videos:flags.20?true send_roundvideos:flags.21?true send_audios:flags.22?true send_voices:flags.23?true send_docs:flags.24?true send_plain:flags.25?true edit_rank:flags.26?true send_reactions:flags.27?true manage_linked_peers:flags.28?true until_date:int = Kenosemop;

inputWallPaper#e630b979 id:long access_hash:long = Bepina;
inputWallPaperSlug#72091c80 slug:string = Bepina;
inputWallPaperNoFile#967a462e id:long = Bepina;

account.wallPapersNotModified#1c199183 = account.Ponogus;
account.wallPapers#cdc3858c hash:long wallpapers:Vector<Gesudevu> = account.Ponogus;

codeSettings#ad253d78 flags:# allow_flashcall:flags.0?true current_number:flags.1?true allow_app_hash:flags.4?true allow_missed_call:flags.5?true allow_firebase:flags.7?true unknown_number:flags.9?true logout_tokens:flags.6?Vector<bytes> token:flags.8?string app_sandbox:flags.8?Bool = Vidubate;

wallPaperSettings#372efcd0 flags:# blur:flags.1?true motion:flags.2?true background_color:flags.0?int second_background_color:flags.4?int third_background_color:flags.5?int fourth_background_color:flags.6?int intensity:flags.3?int rotation:flags.4?int emoticon:flags.7?string = Sevezosi;

autoDownloadSettings#baa57628 flags:# disabled:flags.0?true video_preload_large:flags.1?true audio_preload_next:flags.2?true phonecalls_less_data:flags.3?true stories_preload:flags.4?true photo_size_max:int video_size_max:long file_size_max:long video_upload_maxbitrate:int small_queue_active_operations_max:int large_queue_active_operations_max:int = Dazipuna;

account.autoDownloadSettings#63cacf26 low:Dazipuna medium:Dazipuna high:Dazipuna = account.Pezonam;

emojiKeyword#d5b3b9f9 keyword:string emoticons:Vector<string> = Katonare;
emojiKeywordDeleted#236df622 keyword:string emoticons:Vector<string> = Katonare;

emojiKeywordsDifference#5cc761bd lang_code:string from_version:int version:int keywords:Vector<Katonare> = Tadoloda;

emojiURL#a575739d url:string = Suzevefez;

emojiLanguage#b3fb5361 lang_code:string = Gogama;

folder#ff544e65 flags:# autofill_new_broadcasts:flags.0?true autofill_public_groups:flags.1?true autofill_new_correspondents:flags.2?true id:int title:string photo:flags.3?Makanadog = Zetimug;

inputFolderPeer#fbd2c296 peer:Gobodo folder_id:int = Gipokelo;

folderPeer#e9baa668 peer:Neritelik folder_id:int = Dazodade;

messages.searchCounter#e844ebff flags:# inexact:flags.1?true filter:Tibamokof count:int = messages.Dafizep;

urlAuthResultRequest#bdca6167 flags:# request_write_access:flags.0?true request_phone_number:flags.1?true match_codes_first:flags.5?true is_app:flags.6?true request_wallet:flags.8?true bot:Peranupu domain:string browser:flags.2?string platform:flags.2?string ip:flags.2?string region:flags.2?string match_codes:flags.3?Vector<string> user_id_hint:flags.4?long verified_app_name:flags.7?string tc_session_id:flags.9?long tc_client_id:flags.10?string = Didigili;
urlAuthResultAccepted#623a8fa0 flags:# url:flags.0?string = Didigili;
urlAuthResultDefault#a9d6db1f = Didigili;

channelLocationEmpty#bfb5ad8b = Nizotofi;
channelLocation#209b82db geo_point:Zibimagev address:string = Nizotofi;

peerLocated#ca461b5d peer:Neritelik expires:int distance:int = Gamopune;
peerSelfLocated#f8ec284b expires:int = Gamopune;

restrictionReason#d072acb4 platform:string reason:string text:string = Gomeruvo;

inputTheme#3c5693e9 id:long access_hash:long = Vodafumop;
inputThemeSlug#f5890df1 slug:string = Vodafumop;

theme#a00e67d6 flags:# creator:flags.0?true default:flags.1?true for_chat:flags.5?true id:long access_hash:long slug:string title:string document:flags.2?Lasumiro settings:flags.3?Vector<Tufitepo> emoticon:flags.6?string installs_count:flags.4?int = Pupibam;

account.themesNotModified#f41eb622 = account.Pafumu;
account.themes#9a3d8c6d hash:long themes:Vector<Pupibam> = account.Pafumu;

auth.loginToken#629f1980 expires:int token:bytes = auth.Pefezi;
auth.loginTokenMigrateTo#68e9916 dc_id:int token:bytes = auth.Pefezi;
auth.loginTokenSuccess#390d5c5e authorization:auth.Fumonurir = auth.Pefezi;

account.contentSettings#57e28221 flags:# sensitive_enabled:flags.0?true sensitive_can_change:flags.1?true = account.Babeze;

messages.inactiveChats#a927fec5 dates:Vector<int> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Sokopago;

baseThemeClassic#c3a12462 = Vupipekid;
baseThemeDay#fbd81688 = Vupipekid;
baseThemeNight#b7b31ea8 = Vupipekid;
baseThemeTinted#6d5f77ee = Vupipekid;
baseThemeArctic#5b11125a = Vupipekid;

inputThemeSettings#8fde504f flags:# message_colors_animated:flags.2?true base_theme:Vupipekid accent_color:int outbox_accent_color:flags.3?int message_colors:flags.0?Vector<int> wallpaper:flags.1?Bepina wallpaper_settings:flags.1?Sevezosi = Bepizifi;

themeSettings#fa58b6d4 flags:# message_colors_animated:flags.2?true base_theme:Vupipekid accent_color:int outbox_accent_color:flags.3?int message_colors:flags.0?Vector<int> wallpaper:flags.1?Gesudevu = Tufitepo;

webPageAttributeTheme#54b56617 flags:# documents:flags.0?Vector<Lasumiro> settings:flags.1?Tufitepo = Fivuzapi;
webPageAttributeStory#2e94c3e7 flags:# peer:Neritelik id:int story:flags.0?Lelaki = Fivuzapi;
webPageAttributeStickerSet#50cc03d3 flags:# emojis:flags.0?true text_color:flags.1?true stickers:Vector<Lasumiro> = Fivuzapi;
webPageAttributeUniqueStarGift#cf6f6db8 gift:Nenatuti = Fivuzapi;
webPageAttributeStarGiftCollection#31cad303 icons:Vector<Lasumiro> = Fivuzapi;
webPageAttributeStarGiftAuction#1c641c2 gift:Nenatuti end_date:int = Fivuzapi;
webPageAttributeAiComposeTone#7781fe18 emoji_id:long = Fivuzapi;

messages.votesList#4899484e flags:# count:int votes:Vector<Ziterudi> chats:Vector<Muguzevi> users:Vector<Peranupu> next_offset:flags.0?string = messages.Duzedike;

bankCardOpenUrl#f568028a url:string name:string = Fudepev;

payments.bankCardData#3e24e573 title:string open_urls:Vector<Fudepev> = payments.Fezuganib;

dialogFilter#aa472651 flags:# contacts:flags.0?true non_contacts:flags.1?true groups:flags.2?true broadcasts:flags.3?true bots:flags.4?true exclude_muted:flags.11?true exclude_read:flags.12?true exclude_archived:flags.13?true title_noanimate:flags.28?true id:int title:Norebap emoticon:flags.25?string color:flags.27?int pinned_peers:Vector<Gobodo> include_peers:Vector<Gobodo> exclude_peers:Vector<Gobodo> = Vutesiv;
dialogFilterDefault#363293ae = Vutesiv;
dialogFilterChatlist#96537bd7 flags:# has_my_invites:flags.26?true title_noanimate:flags.28?true id:int title:Norebap emoticon:flags.25?string color:flags.27?int pinned_peers:Vector<Gobodo> include_peers:Vector<Gobodo> = Vutesiv;

dialogFilterSuggested#77744d4a filter:Vutesiv description:string = Debizolug;

statsDateRangeDays#b637edaf min_date:int max_date:int = Falizodu;

statsAbsValueAndPrev#cb43acde current:double previous:double = Misosil;

statsPercentValue#cbce2fe0 part:double total:double = Degose;

statsGraphAsync#4a27eb2d token:string = Sodege;
statsGraphError#bedc9822 error:string = Sodege;
statsGraph#8ea464b6 flags:# json:Kafagu zoom_token:flags.0?string = Sodege;

stats.broadcastStats#396ca5fc period:Falizodu followers:Misosil views_per_post:Misosil shares_per_post:Misosil reactions_per_post:Misosil views_per_story:Misosil shares_per_story:Misosil reactions_per_story:Misosil enabled_notifications:Degose growth_graph:Sodege followers_graph:Sodege mute_graph:Sodege top_hours_graph:Sodege interactions_graph:Sodege iv_interactions_graph:Sodege views_by_source_graph:Sodege new_followers_by_source_graph:Sodege languages_graph:Sodege reactions_by_emotion_graph:Sodege story_interactions_graph:Sodege story_reactions_by_emotion_graph:Sodege recent_posts_interactions:Vector<Ramunebe> = stats.Vunideze;

help.promoDataEmpty#98f6ac75 expires:int = help.Libopude;
help.promoData#8a4d87a flags:# proxy:flags.0?true expires:int peer:flags.3?Neritelik psa_type:flags.1?string psa_message:flags.2?string pending_suggestions:Vector<string> dismissed_suggestions:Vector<string> custom_pending_suggestion:flags.4?Visukip chats:Vector<Muguzevi> users:Vector<Peranupu> = help.Libopude;

videoSize#de33b094 flags:# type:string w:int h:int size:int video_start_ts:flags.0?double = Butuvap;
videoSizeEmojiMarkup#f85c413c emoji_id:long background_colors:Vector<int> = Butuvap;
videoSizeStickerMarkup#da082fe stickerset:Fifare sticker_id:long background_colors:Vector<int> = Butuvap;

statsGroupTopPoster#9d04af9b user_id:long messages:int avg_chars:int = Kobemigu;

statsGroupTopAdmin#d7584c87 user_id:long deleted:int kicked:int banned:int = Zuzinod;

statsGroupTopInviter#535f779d user_id:long invitations:int = Rutizi;

stats.megagroupStats#ef7ff916 period:Falizodu members:Misosil messages:Misosil viewers:Misosil posters:Misosil growth_graph:Sodege members_graph:Sodege new_members_by_source_graph:Sodege languages_graph:Sodege messages_graph:Sodege actions_graph:Sodege top_hours_graph:Sodege weekdays_graph:Sodege top_posters:Vector<Kobemigu> top_admins:Vector<Zuzinod> top_inviters:Vector<Rutizi> users:Vector<Peranupu> = stats.Korosib;

globalPrivacySettings#fe41b34f flags:# archive_and_mute_new_noncontact_peers:flags.0?true keep_archived_unmuted:flags.1?true keep_archived_folders:flags.2?true hide_read_marks:flags.3?true new_noncontact_peers_require_premium:flags.4?true display_gifts_button:flags.7?true noncontact_peers_paid_stars:flags.5?long disallowed_gifts:flags.6?Nibusuko = Ramivar;

help.countryCode#4203c5ef flags:# country_code:string prefixes:flags.0?Vector<string> patterns:flags.1?Vector<string> = help.Sorudeve;

help.country#c3878e23 flags:# hidden:flags.0?true iso2:string default_name:string name:flags.1?string country_codes:Vector<help.Sorudeve> = help.Muzitiva;

help.countriesListNotModified#93cc1f32 = help.Zedumir;
help.countriesList#87d0759e countries:Vector<help.Muzitiva> hash:int = help.Zedumir;

messageViews#455b853d flags:# views:flags.0?int forwards:flags.1?int replies:flags.2?Gagoduk = Mudubase;

messages.messageViews#b6c4f543 views:Vector<Mudubase> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Rulezuk;

messages.discussionMessage#a6341782 flags:# messages:Vector<Lozavezu> max_id:flags.0?int read_inbox_max_id:flags.1?int read_outbox_max_id:flags.2?int unread_count:int chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Fubeboris;

messageReplyHeader#ddb5ab75 flags:# reply_to_scheduled:flags.2?true forum_topic:flags.3?true quote:flags.9?true reply_to_ephemeral:flags.13?true reply_to_msg_id:flags.4?int reply_to_peer_id:flags.0?Neritelik reply_from:flags.5?Togadapof reply_media:flags.8?Nugapebes reply_to_top_id:flags.1?int quote_text:flags.6?string quote_entities:flags.7?Vector<Paruzofur> quote_offset:flags.10?int todo_item_id:flags.11?int poll_option:flags.12?bytes quote_rich:flags.14?Vector<Libuza> = Zevekere;
messageReplyStoryHeader#e5af939 peer:Neritelik story_id:int = Zevekere;

messageReplies#83d60fc2 flags:# comments:flags.0?true replies:int replies_pts:int recent_repliers:flags.1?Vector<Neritelik> channel_id:flags.0?long max_id:flags.2?int read_max_id:flags.3?int = Gagoduk;

peerBlocked#e8fd8014 peer_id:Neritelik date:int = Bipazod;

stats.messageStats#7fe91c14 views_graph:Sodege reactions_by_emotion_graph:Sodege = stats.Dobivotem;

groupCallDiscarded#7780bcb4 id:long access_hash:long duration:int = Gimudepa;
groupCall#efb2b617 flags:# join_muted:flags.1?true can_change_join_muted:flags.2?true join_date_asc:flags.6?true schedule_start_subscribed:flags.8?true can_start_video:flags.9?true record_video_active:flags.11?true rtmp_stream:flags.12?true listeners_hidden:flags.13?true conference:flags.14?true creator:flags.15?true messages_enabled:flags.17?true can_change_messages_enabled:flags.18?true min:flags.19?true id:long access_hash:long participants_count:int title:flags.3?string stream_dc_id:flags.4?int record_start_date:flags.5?int schedule_date:flags.7?int unmuted_video_count:flags.10?int unmuted_video_limit:int version:int invite_link:flags.16?string send_paid_messages_stars:flags.20?long default_send_as:flags.21?Neritelik = Gimudepa;

inputGroupCall#d8aa840f id:long access_hash:long = Dazesi;
inputGroupCallSlug#fe06823f slug:string = Dazesi;
inputGroupCallInviteMessage#8c10603f msg_id:int = Dazesi;

groupCallParticipant#2a3dc7ac flags:# muted:flags.0?true left:flags.1?true can_self_unmute:flags.2?true just_joined:flags.4?true versioned:flags.5?true min:flags.8?true muted_by_you:flags.9?true volume_by_admin:flags.10?true self:flags.12?true video_joined:flags.15?true peer:Neritelik date:int active_date:flags.3?int source:int volume:flags.7?int about:flags.11?string raise_hand_rating:flags.13?long video:flags.6?Pipolibo presentation:flags.14?Pipolibo paid_stars_total:flags.16?long = Tisofir;

phone.groupCall#9e727aad call:Gimudepa participants:Vector<Tisofir> participants_next_offset:string chats:Vector<Muguzevi> users:Vector<Peranupu> = phone.Zofizare;

phone.groupParticipants#f47751b6 count:int participants:Vector<Tisofir> next_offset:string chats:Vector<Muguzevi> users:Vector<Peranupu> version:int = phone.Felokami;

inlineQueryPeerTypeSameBotPM#3081ed9d = Nirovim;
inlineQueryPeerTypePM#833c0fac = Nirovim;
inlineQueryPeerTypeChat#d766c50a = Nirovim;
inlineQueryPeerTypeMegagroup#5ec4be43 = Nirovim;
inlineQueryPeerTypeBroadcast#6334ee9a = Nirovim;
inlineQueryPeerTypeBotPM#e3b2d0c = Nirovim;

messages.historyImport#1662af0b id:long = messages.Tozevebu;

messages.historyImportParsed#5e0fb7b9 flags:# pm:flags.0?true group:flags.1?true title:flags.2?string = messages.Kovabef;

messages.affectedFoundMessages#ef8d3e6c pts:int pts_count:int offset:int messages:Vector<int> = messages.Vefepogo;

chatInviteImporter#8c5adfd9 flags:# requested:flags.0?true via_chatlist:flags.3?true user_id:long date:int about:flags.2?string approved_by:flags.1?long = Sidipade;

messages.exportedChatInvites#bdc62dcc count:int invites:Vector<Duduli> users:Vector<Peranupu> = messages.Bumemon;

messages.exportedChatInvite#1871be50 invite:Duduli users:Vector<Peranupu> = messages.Mitisote;
messages.exportedChatInviteReplaced#222600ef invite:Duduli new_invite:Duduli users:Vector<Peranupu> = messages.Mitisote;

messages.chatInviteImporters#81b6b00a count:int importers:Vector<Sidipade> users:Vector<Peranupu> = messages.Pimigego;

chatAdminWithInvites#f2ecef23 admin_id:long invites_count:int revoked_invites_count:int = Regeve;

messages.chatAdminsWithInvites#b69b72d7 admins:Vector<Regeve> users:Vector<Peranupu> = messages.Lemagul;

messages.checkedHistoryImportPeer#a24de717 confirm_text:string = messages.Fefisenen;

phone.joinAsPeers#afe5623f peers:Vector<Neritelik> chats:Vector<Muguzevi> users:Vector<Peranupu> = phone.Getugi;

phone.exportedGroupCallInvite#204bd158 link:string = phone.Pimozotep;

groupCallParticipantVideoSourceGroup#dcb118b7 semantics:string sources:Vector<int> = Zuvodazod;

groupCallParticipantVideo#67753ac8 flags:# paused:flags.0?true endpoint:string source_groups:Vector<Zuvodazod> audio_source:flags.1?int = Pipolibo;

stickers.suggestedShortName#85fea03f short_name:string = stickers.Napipubem;

botCommandScopeDefault#2f6cb2ab = Nokaledu;
botCommandScopeUsers#3c4f04d8 = Nokaledu;
botCommandScopeChats#6fe1a881 = Nokaledu;
botCommandScopeChatAdmins#b9aa606a = Nokaledu;
botCommandScopePeer#db9d897d peer:Gobodo = Nokaledu;
botCommandScopePeerAdmins#3fd863d1 peer:Gobodo = Nokaledu;
botCommandScopePeerUser#a1321f3 peer:Gobodo user_id:Memumope = Nokaledu;

account.resetPasswordFailedWait#e3779861 retry_date:int = account.Dinigunep;
account.resetPasswordRequestedWait#e9effc7d until_date:int = account.Dinigunep;
account.resetPasswordOk#e926d63e = account.Dinigunep;

chatTheme#c3dffc04 emoticon:string = Relulebib;
chatThemeUniqueGift#3458f9c8 gift:Nenatuti theme_settings:Vector<Tufitepo> = Relulebib;

account.chatThemesNotModified#e011e1c4 = account.Firobuvor;
account.chatThemes#be098173 flags:# hash:long themes:Vector<Relulebib> chats:Vector<Muguzevi> users:Vector<Peranupu> next_offset:flags.0?string = account.Firobuvor;

sponsoredMessage#7dbf8673 flags:# recommended:flags.5?true can_report:flags.12?true random_id:bytes url:string title:string message:string entities:flags.1?Vector<Paruzofur> photo:flags.6?Potekusa media:flags.14?Nugapebes color:flags.13?Rurariguf button_text:string sponsor_info:flags.7?string additional_info:flags.8?string min_display_duration:flags.15?int max_display_duration:flags.15?int = Sekuvaruv;

messages.sponsoredMessages#ffda656d flags:# posts_between:flags.0?int start_delay:flags.1?int between_delay:flags.2?int messages:Vector<Sekuvaruv> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Pukidavad;
messages.sponsoredMessagesEmpty#1839490f = messages.Pukidavad;

searchResultsCalendarPeriod#c9b0539f date:int min_msg_id:int max_msg_id:int count:int = Dezopu;

messages.searchResultsCalendar#147ee23c flags:# inexact:flags.0?true count:int min_date:int min_msg_id:int offset_id_offset:flags.1?int periods:Vector<Dezopu> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Dunorev;

searchResultPosition#7f648b67 msg_id:int date:int offset:int = Ponofagi;

messages.searchResultsPositions#53b22baf count:int positions:Vector<Ponofagi> = messages.Zukoposu;

channels.sendAsPeers#f496b0c6 peers:Vector<Tesivegos> chats:Vector<Muguzevi> users:Vector<Peranupu> = channels.Nilesivim;

users.userFull#3b6d152e full_user:Rupobopef chats:Vector<Muguzevi> users:Vector<Peranupu> = users.Gonanidur;

messages.peerSettings#6880b94d settings:Famipe chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Sobirin;

auth.loggedOut#c3a2835f flags:# future_auth_token:flags.0?bytes = auth.Zoruru;

reactionCount#a3d1cb80 flags:# chosen_order:flags.0?int reaction:Zobegalo count:int = Nifitape;

messageReactions#a339f0b flags:# min:flags.0?true can_see_list:flags.2?true reactions_as_tags:flags.3?true results:Vector<Nifitape> recent_reactions:flags.1?Vector<Sodovil> top_reactors:flags.4?Vector<Matumebof> = Kovono;

messages.messageReactionsList#31bd492d flags:# count:int reactions:Vector<Sodovil> chats:Vector<Muguzevi> users:Vector<Peranupu> next_offset:flags.0?string = messages.Dabagupo;

availableReaction#c077ec01 flags:# inactive:flags.0?true premium:flags.2?true reaction:string title:string static_icon:Lasumiro appear_animation:Lasumiro select_animation:Lasumiro activate_animation:Lasumiro effect_animation:Lasumiro around_animation:flags.1?Lasumiro center_icon:flags.1?Lasumiro = Fodoko;

messages.availableReactionsNotModified#9f071957 = messages.Gagizid;
messages.availableReactions#768e3aad hash:int reactions:Vector<Fodoko> = messages.Gagizid;

messagePeerReaction#8c79b63c flags:# big:flags.0?true unread:flags.1?true my:flags.2?true peer_id:Neritelik date:int reaction:Zobegalo = Sodovil;

groupCallStreamChannel#80eb48af channel:int scale:int last_timestamp_ms:long = Favogi;

phone.groupCallStreamChannels#d0e482b2 channels:Vector<Favogi> = phone.Velomev;

phone.groupCallStreamRtmpUrl#2dbf3432 url:string key:string = phone.Regeseval;

attachMenuBotIconColor#4576f3f0 name:string color:int = Vesigopu;

attachMenuBotIcon#b2a7386b flags:# name:string icon:Lasumiro colors:flags.0?Vector<Vesigopu> = Ledafad;

attachMenuBot#d90d8dfe flags:# inactive:flags.0?true has_settings:flags.1?true request_write_access:flags.2?true show_in_attach_menu:flags.3?true show_in_side_menu:flags.4?true side_menu_disclaimer_needed:flags.5?true bot_id:long short_name:string peer_types:flags.3?Vector<Ratatek> icons:Vector<Ledafad> = Runebus;

attachMenuBotsNotModified#f1d88a5c = Pobegob;
attachMenuBots#3c4301c0 hash:long bots:Vector<Runebus> users:Vector<Peranupu> = Pobegob;

attachMenuBotsBot#93bf667f bot:Runebus users:Vector<Peranupu> = Fidite;

webViewResultUrl#4d22ff98 flags:# fullsize:flags.1?true fullscreen:flags.2?true same_origin:flags.3?true query_id:flags.0?long url:string = Pazeta;

webViewMessageSent#c94511c flags:# msg_id:flags.0?Gumeris = Kaferodop;

botMenuButtonDefault#7533a588 = Tikafodil;
botMenuButtonCommands#4258c205 = Tikafodil;
botMenuButton#c7b57ce6 text:string url:string = Tikafodil;

account.savedRingtonesNotModified#fbf6e8b1 = account.Sonegelo;
account.savedRingtones#c1e92cc5 hash:long ringtones:Vector<Lasumiro> = account.Sonegelo;

notificationSoundDefault#97e8bebe = Lefako;
notificationSoundNone#6f0c34df = Lefako;
notificationSoundLocal#830b9ae4 title:string data:string = Lefako;
notificationSoundRingtone#ff6c8049 id:long = Lefako;

account.savedRingtone#b7263f6d = account.Sezulode;
account.savedRingtoneConverted#1f307eb7 document:Lasumiro = account.Sezulode;

attachMenuPeerTypeSameBotPM#7d6be90e = Ratatek;
attachMenuPeerTypeBotPM#c32bfa1a = Ratatek;
attachMenuPeerTypePM#f146d31f = Ratatek;
attachMenuPeerTypeChat#509113f = Ratatek;
attachMenuPeerTypeBroadcast#7bfbdefc = Ratatek;

inputInvoiceMessage#c5b56859 peer:Gobodo msg_id:int = Folemagi;
inputInvoiceSlug#c326caef slug:string = Folemagi;
inputInvoicePremiumGiftCode#98986c0d purpose:Lekuzo option:Ratabasir = Folemagi;
inputInvoiceStars#65f00ce3 purpose:Lekuzo = Folemagi;
inputInvoiceChatInviteSubscription#34e793f1 hash:string = Folemagi;
inputInvoiceStarGift#e8625e92 flags:# hide_name:flags.0?true include_upgrade:flags.2?true peer:Gobodo gift_id:long message:flags.1?Norebap = Folemagi;
inputInvoiceStarGiftUpgrade#4d818d5d flags:# keep_original_details:flags.0?true stargift:Ributed = Folemagi;
inputInvoiceStarGiftTransfer#4a5f5bd9 stargift:Ributed to_id:Gobodo = Folemagi;
inputInvoicePremiumGiftStars#dabab2ef flags:# user_id:Memumope months:int message:flags.0?Norebap = Folemagi;
inputInvoiceBusinessBotTransferStars#f4997e42 bot:Memumope stars:long = Folemagi;
inputInvoiceStarGiftResale#e9b0c658 flags:# ton:flags.0?true show_name:flags.2?true slug:string to_id:Gobodo message:flags.1?Norebap = Folemagi;
inputInvoiceStarGiftPrepaidUpgrade#9a0b48b8 peer:Gobodo hash:string = Folemagi;
inputInvoicePremiumAuthCode#3e77f614 purpose:Lekuzo = Folemagi;
inputInvoiceStarGiftDropOriginalDetails#923d8d1 stargift:Ributed = Folemagi;
inputInvoiceStarGiftAuctionBid#1ecafa10 flags:# hide_name:flags.0?true update_bid:flags.2?true peer:flags.3?Gobodo gift_id:long bid_amount:long message:flags.1?Norebap = Folemagi;

payments.exportedInvoice#aed0cbd9 url:string = payments.Zibelu;

messages.transcribedAudio#cfb9d957 flags:# pending:flags.0?true transcription_id:long text:string trial_remains_num:flags.1?int trial_remains_until_date:flags.1?int = messages.Rivuvok;

help.premiumPromo#5334759c status_text:string status_entities:Vector<Paruzofur> video_sections:Vector<string> videos:Vector<Lasumiro> period_options:Vector<Gomunu> users:Vector<Peranupu> = help.Timorufig;

inputStorePaymentPremiumSubscription#a6751e66 flags:# restore:flags.0?true upgrade:flags.1?true = Lekuzo;
inputStorePaymentGiftPremium#616f7fe8 user_id:Memumope currency:string amount:long = Lekuzo;
inputStorePaymentPremiumGiftCode#fb790393 flags:# users:Vector<Memumope> boost_peer:flags.0?Gobodo currency:string amount:long message:flags.1?Norebap = Lekuzo;
inputStorePaymentPremiumGiveaway#160544ca flags:# only_new_subscribers:flags.0?true winners_are_visible:flags.3?true boost_peer:Gobodo additional_peers:flags.1?Vector<Gobodo> countries_iso2:flags.2?Vector<string> prize_description:flags.4?string random_id:long until_date:int currency:string amount:long = Lekuzo;
inputStorePaymentStarsTopup#f9a2a6cb flags:# stars:long currency:string amount:long spend_purpose_peer:flags.0?Gobodo = Lekuzo;
inputStorePaymentStarsGift#1d741ef7 user_id:Memumope stars:long currency:string amount:long = Lekuzo;
inputStorePaymentStarsGiveaway#751f08fa flags:# only_new_subscribers:flags.0?true winners_are_visible:flags.3?true stars:long boost_peer:Gobodo additional_peers:flags.1?Vector<Gobodo> countries_iso2:flags.2?Vector<string> prize_description:flags.4?string random_id:long until_date:int currency:string amount:long users:int = Lekuzo;
inputStorePaymentAuthCode#3fc18057 flags:# restore:flags.0?true phone_number:string phone_code_hash:string premium_days:int currency:string amount:long = Lekuzo;

paymentFormMethod#88f8f21b url:string title:string = Pufuto;

emojiStatusEmpty#2de11aae = Pivutop;
emojiStatus#e7ff068a flags:# document_id:long until:flags.0?int = Pivutop;
emojiStatusCollectible#7184603b flags:# collectible_id:long document_id:long title:string slug:string pattern_document_id:long center_color:int edge_color:int pattern_color:int text_color:int until:flags.0?int = Pivutop;
inputEmojiStatusCollectible#7141dbf flags:# collectible_id:long until:flags.0?int = Pivutop;

account.emojiStatusesNotModified#d08ce645 = account.Gezezuvor;
account.emojiStatuses#90c467d1 hash:long statuses:Vector<Pivutop> = account.Gezezuvor;

reactionEmpty#79f5d419 = Zobegalo;
reactionEmoji#1b2286b8 emoticon:string = Zobegalo;
reactionCustomEmoji#8935fc73 document_id:long = Zobegalo;
reactionPaid#523da4eb = Zobegalo;

chatReactionsNone#eafc32bc = Firelan;
chatReactionsAll#52928bca flags:# allow_custom:flags.0?true = Firelan;
chatReactionsSome#661d4037 reactions:Vector<Zobegalo> = Firelan;

messages.reactionsNotModified#b06fdbdf = messages.Dofasiv;
messages.reactions#eafdf716 hash:long reactions:Vector<Zobegalo> = messages.Dofasiv;

emailVerifyPurposeLoginSetup#4345be73 phone_number:string phone_code_hash:string = Razagobu;
emailVerifyPurposeLoginChange#527d22eb = Razagobu;
emailVerifyPurposePassport#bbf51685 = Razagobu;

emailVerificationCode#922e55a9 code:string = Fegobufa;
emailVerificationGoogle#db909ec2 token:string = Fegobufa;
emailVerificationApple#96d074fd token:string = Fegobufa;

account.emailVerified#2b96cd1b email:string = account.Nimakekam;
account.emailVerifiedLogin#e1bb0d61 email:string sent_code:auth.Megazake = account.Nimakekam;

premiumSubscriptionOption#5f2d1df2 flags:# current:flags.1?true can_purchase_upgrade:flags.2?true transaction:flags.3?string months:int currency:string amount:long bot_url:string store_product:flags.0?string = Gomunu;

sendAsPeer#b81c7034 flags:# premium_required:flags.0?true peer:Neritelik = Tesivegos;

messageExtendedMediaPreview#ad628cc8 flags:# w:flags.0?int h:flags.0?int thumb:flags.1?Dapuzug video_duration:flags.2?int = Tepegas;
messageExtendedMedia#ee479c64 media:Nugapebes = Tepegas;

stickerKeyword#fcfeb29c document_id:long keyword:Vector<string> = Dasakod;

username#b4073647 flags:# editable:flags.0?true active:flags.1?true deletable:flags.2?true expired:flags.3?true username:string = Morameban;

forumTopicDeleted#23f109b id:int = Norupa;
forumTopic#fcdad815 flags:# my:flags.1?true closed:flags.2?true pinned:flags.3?true short:flags.5?true hidden:flags.6?true title_missing:flags.7?true id:int date:int peer:Neritelik title:string icon_color:int icon_emoji_id:flags.0?long top_message:int read_inbox_max_id:int read_outbox_max_id:int unread_count:int unread_mentions_count:int unread_reactions_count:int unread_poll_votes_count:int from_id:Neritelik notify_settings:Zigefovob draft:flags.4?Vutirufop = Norupa;

messages.forumTopics#367617d3 flags:# order_by_create_date:flags.0?true count:int topics:Vector<Norupa> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> pts:int = messages.Pugisot;

defaultHistoryTTL#43b46b20 period:int = Naletaf;

exportedContactToken#41bf109b url:string expires:int = Lekozona;

requestPeerTypeUser#5f3b8a00 flags:# bot:flags.0?Bool premium:flags.1?Bool = Dakusekat;
requestPeerTypeChat#c9f06e1b flags:# creator:flags.0?true bot_participant:flags.5?true has_username:flags.3?Bool forum:flags.4?Bool user_admin_rights:flags.1?Pukerasof bot_admin_rights:flags.2?Pukerasof = Dakusekat;
requestPeerTypeBroadcast#339bef6c flags:# creator:flags.0?true has_username:flags.3?Bool user_admin_rights:flags.1?Pukerasof bot_admin_rights:flags.2?Pukerasof = Dakusekat;
requestPeerTypeCreateBot#3e81e078 flags:# bot_managed:flags.0?true suggested_name:flags.1?string suggested_username:flags.2?string = Dakusekat;

emojiListNotModified#481eadfa = Muroveb;
emojiList#7a1e11d1 hash:long document_id:Vector<long> = Muroveb;

emojiGroup#7a9abda9 title:string icon_emoji_id:long emoticons:Vector<string> = Livolabed;
emojiGroupGreeting#80d26cc7 title:string icon_emoji_id:long emoticons:Vector<string> = Livolabed;
emojiGroupPremium#93bcf34 title:string icon_emoji_id:long = Livolabed;

messages.emojiGroupsNotModified#6fb4ad87 = messages.Zanogonaf;
messages.emojiGroups#881fb94b hash:int groups:Vector<Livolabed> = messages.Zanogonaf;

textWithEntities#751f3146 text:string entities:Vector<Paruzofur> = Norebap;

messages.translateResult#33db32f8 result:Vector<Norebap> = messages.Takezu;

autoSaveSettings#c84834ce flags:# photos:flags.0?true videos:flags.1?true video_max_size:flags.2?long = Nusuzise;

autoSaveException#81602d47 peer:Neritelik settings:Nusuzise = Demuvo;

account.autoSaveSettings#4c3e069d users_settings:Nusuzise chats_settings:Nusuzise broadcasts_settings:Nusuzise exceptions:Vector<Demuvo> chats:Vector<Muguzevi> users:Vector<Peranupu> = account.Polikosob;

help.appConfigNotModified#7cde641d = help.Vesomadef;
help.appConfig#dd18782e hash:int config:Subaloloz = help.Vesomadef;

inputBotAppID#a920bd7a id:long access_hash:long = Faratun;
inputBotAppShortName#908c0407 bot_id:Memumope short_name:string = Faratun;

botAppNotModified#5da674b7 = Piludu;
botApp#95fcd1d6 flags:# id:long access_hash:long short_name:string title:string description:string photo:Potekusa document:flags.0?Lasumiro hash:long = Piludu;

messages.botApp#eb50adf5 flags:# inactive:flags.0?true request_write_access:flags.1?true has_settings:flags.2?true app:Piludu = messages.Miramabib;

inlineBotWebView#b57295d5 text:string url:string = Davisa;

readParticipantDate#4a4ff172 user_id:long date:int = Muvamaf;

inputChatlistDialogFilter#f3e0da33 filter_id:int = Pamepufi;

exportedChatlistInvite#c5181ac flags:# title:string url:string peers:Vector<Neritelik> = Pafurudo;

chatlists.exportedChatlistInvite#10e6e3a6 filter:Vutesiv invite:Pafurudo = chatlists.Nakadod;

chatlists.exportedInvites#10ab6dc7 invites:Vector<Pafurudo> chats:Vector<Muguzevi> users:Vector<Peranupu> = chatlists.Nufalab;

chatlists.chatlistInviteAlready#fa87f659 filter_id:int missing_peers:Vector<Neritelik> already_peers:Vector<Neritelik> chats:Vector<Muguzevi> users:Vector<Peranupu> = chatlists.Gemumaril;
chatlists.chatlistInvite#f10ece2f flags:# title_noanimate:flags.1?true title:Norebap emoticon:flags.0?string peers:Vector<Neritelik> chats:Vector<Muguzevi> users:Vector<Peranupu> = chatlists.Gemumaril;

chatlists.chatlistUpdates#93bd878d missing_peers:Vector<Neritelik> chats:Vector<Muguzevi> users:Vector<Peranupu> = chatlists.Zasibasu;

bots.botInfo#e8a775b0 name:string about:string description:string = bots.Bolasov;

messagePeerVote#b6cc2d5c peer:Neritelik option:bytes date:int = Ziterudi;
messagePeerVoteInputOption#74cda504 peer:Neritelik date:int = Ziterudi;
messagePeerVoteMultiple#4628f6e6 peer:Neritelik options:Vector<bytes> date:int = Ziterudi;

storyViews#8d595cd6 flags:# has_viewers:flags.1?true views_count:int forwards_count:flags.2?int reactions:flags.3?Vector<Nifitape> reactions_count:flags.4?int recent_viewers:flags.0?Vector<long> = Kufore;

storyItemDeleted#51e6ee4f id:int = Lelaki;
storyItemSkipped#ffadc913 flags:# close_friends:flags.8?true live:flags.9?true id:int date:int expire_date:int = Lelaki;
storyItem#16a4b93c flags:# pinned:flags.5?true public:flags.7?true close_friends:flags.8?true min:flags.9?true noforwards:flags.10?true edited:flags.11?true contacts:flags.12?true selected_contacts:flags.13?true out:flags.16?true id:int date:int from_id:flags.18?Neritelik fwd_from:flags.17?Babobu expire_date:int caption:flags.0?string entities:flags.1?Vector<Paruzofur> media:Nugapebes media_areas:flags.14?Vector<Nabutilul> privacy:flags.2?Vector<Panugufe> views:flags.3?Kufore sent_reaction:flags.15?Zobegalo albums:flags.19?Vector<int> music:flags.20?Lasumiro = Lelaki;

stories.allStoriesNotModified#1158fe3e flags:# state:string stealth_mode:Riparaber = stories.Tefitus;
stories.allStories#6efc5e81 flags:# has_more:flags.0?true count:int state:string peer_stories:Vector<Gozomegis> chats:Vector<Muguzevi> users:Vector<Peranupu> stealth_mode:Riparaber = stories.Tefitus;

stories.stories#63c3dd0a flags:# count:int stories:Vector<Lelaki> pinned_to_top:flags.0?Vector<int> chats:Vector<Muguzevi> users:Vector<Peranupu> = stories.Rodoki;

storyView#b0bdeac5 flags:# blocked:flags.0?true blocked_my_stories_from:flags.1?true user_id:long date:int reaction:flags.2?Zobegalo = Tezunakom;
storyViewPublicForward#9083670b flags:# blocked:flags.0?true blocked_my_stories_from:flags.1?true message:Lozavezu = Tezunakom;
storyViewPublicRepost#bd74cf49 flags:# blocked:flags.0?true blocked_my_stories_from:flags.1?true peer_id:Neritelik story:Lelaki = Tezunakom;

stories.storyViewsList#59d78fc5 flags:# count:int views_count:int forwards_count:int reactions_count:int views:Vector<Tezunakom> chats:Vector<Muguzevi> users:Vector<Peranupu> next_offset:flags.0?string = stories.Vozoka;

stories.storyViews#de9eed1d views:Vector<Kufore> users:Vector<Peranupu> = stories.Lenikuzos;

inputReplyToMessage#75c1ad70 flags:# reply_to_msg_id:int top_msg_id:flags.0?int reply_to_peer_id:flags.1?Gobodo quote_text:flags.2?string quote_entities:flags.3?Vector<Paruzofur> quote_offset:flags.4?int monoforum_peer_id:flags.5?Gobodo todo_item_id:flags.6?int poll_option:flags.7?bytes quote_rich:flags.8?Vector<Libuza> = Nafinorim;
inputReplyToStory#5881323a peer:Gobodo story_id:int = Nafinorim;
inputReplyToMonoForum#69d66c45 monoforum_peer_id:Gobodo = Nafinorim;
inputReplyToEphemeralMessage#4119b95e id:int = Nafinorim;

exportedStoryLink#3fc9053b link:string = Sabivel;

storiesStealthMode#712e27fd flags:# active_until_date:flags.0?int cooldown_until_date:flags.1?int = Riparaber;

mediaAreaCoordinates#cfc9e002 flags:# x:double y:double w:double h:double rotation:double radius:flags.0?double = Resoginen;

mediaAreaVenue#be82db9c coordinates:Resoginen geo:Zibimagev title:string address:string provider:string venue_id:string venue_type:string = Nabutilul;
inputMediaAreaVenue#b282217f coordinates:Resoginen query_id:long result_id:string = Nabutilul;
mediaAreaGeoPoint#cad5452d flags:# coordinates:Resoginen geo:Zibimagev address:flags.0?Tanuliseg = Nabutilul;
mediaAreaSuggestedReaction#14455871 flags:# dark:flags.0?true flipped:flags.1?true coordinates:Resoginen reaction:Zobegalo = Nabutilul;
mediaAreaChannelPost#770416af coordinates:Resoginen channel_id:long msg_id:int = Nabutilul;
inputMediaAreaChannelPost#2271f2bf coordinates:Resoginen channel:Makonavif msg_id:int = Nabutilul;
mediaAreaUrl#37381085 coordinates:Resoginen url:string = Nabutilul;
mediaAreaWeather#49a6549c coordinates:Resoginen emoji:string temperature_c:double color:int = Nabutilul;
mediaAreaStarGift#5787686d coordinates:Resoginen slug:string = Nabutilul;

peerStories#9a35e999 flags:# peer:Neritelik max_read_id:flags.0?int stories:Vector<Lelaki> = Gozomegis;

stories.peerStories#cae68768 stories:Gozomegis chats:Vector<Muguzevi> users:Vector<Peranupu> = stories.Bivigi;

messages.webPage#fd5e12bd webpage:Bugimu chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Sosesuli;

premiumGiftCodeOption#257e962b flags:# users:int months:int store_product:flags.0?string store_quantity:flags.1?int currency:string amount:long = Ratabasir;

payments.checkedGiftCode#eb983f8f flags:# via_giveaway:flags.2?true from_id:flags.4?Neritelik giveaway_msg_id:flags.3?int to_id:flags.0?long date:int days:int used_date:flags.1?int chats:Vector<Muguzevi> users:Vector<Peranupu> = payments.Gutogen;

payments.giveawayInfo#4367daa0 flags:# participating:flags.0?true preparing_results:flags.3?true start_date:int joined_too_early_date:flags.1?int admin_disallowed_chat_id:flags.2?long disallowed_country:flags.4?string = payments.Lezuteb;
payments.giveawayInfoResults#e175e66f flags:# winner:flags.0?true refunded:flags.1?true start_date:int gift_code_slug:flags.3?string stars_prize:flags.4?long finish_date:int winners_count:int activated_count:flags.2?int = payments.Lezuteb;

prepaidGiveaway#b2539d54 id:long months:int quantity:int date:int = Fubaguza;
prepaidStarsGiveaway#9a9d77e0 id:long stars:long quantity:int boosts:int date:int = Fubaguza;

boost#4b3e14d6 flags:# gift:flags.1?true giveaway:flags.2?true unclaimed:flags.3?true id:string user_id:flags.0?long giveaway_msg_id:flags.2?int date:int expires:int used_gift_slug:flags.4?string multiplier:flags.5?int stars:flags.6?long = Momabula;

premium.boostsList#86f8613c flags:# count:int boosts:Vector<Momabula> next_offset:flags.0?string users:Vector<Peranupu> = premium.Ritagili;

myBoost#c448415c flags:# slot:int peer:flags.0?Neritelik date:int expires:int cooldown_until_date:flags.1?int = Gepibatap;

premium.myBoosts#9ae228e2 my_boosts:Vector<Gepibatap> chats:Vector<Muguzevi> users:Vector<Peranupu> = premium.Duvalodep;

premium.boostsStatus#4959427a flags:# my_boost:flags.2?true level:int current_level_boosts:int boosts:int gift_boosts:flags.4?int next_level_boosts:flags.0?int premium_audience:flags.1?Degose boost_url:string prepaid_giveaways:flags.3?Vector<Fubaguza> my_boost_slots:flags.2?Vector<int> = premium.Kakolur;

storyFwdHeader#b826e150 flags:# modified:flags.3?true from:flags.0?Neritelik from_name:flags.1?string story_id:flags.2?int = Babobu;

postInteractionCountersMessage#e7058e7f msg_id:int views:int forwards:int reactions:int = Ramunebe;
postInteractionCountersStory#8a480e27 story_id:int views:int forwards:int reactions:int = Ramunebe;

stats.storyStats#50cd067c views_graph:Sodege reactions_by_emotion_graph:Sodege = stats.Relirag;

publicForwardMessage#1f2bf4a message:Lozavezu = Piduvir;
publicForwardStory#edf3add0 peer:Neritelik story:Lelaki = Piduvir;

stats.publicForwards#93037e20 flags:# count:int forwards:Vector<Piduvir> next_offset:flags.0?string chats:Vector<Muguzevi> users:Vector<Peranupu> = stats.Dusirepi;

peerColor#b54b5acf flags:# color:flags.0?int background_emoji_id:flags.1?long = Rurariguf;
peerColorCollectible#b9c0639a flags:# collectible_id:long gift_emoji_id:long background_emoji_id:long accent_color:int colors:Vector<int> dark_accent_color:flags.0?int dark_colors:flags.1?Vector<int> = Rurariguf;
inputPeerColorCollectible#b8ea86a9 collectible_id:long = Rurariguf;

help.peerColorSet#26219a58 colors:Vector<int> = help.Kizupimar;
help.peerColorProfileSet#767d61eb palette_colors:Vector<int> bg_colors:Vector<int> story_colors:Vector<int> = help.Kizupimar;

help.peerColorOption#adec6ebe flags:# hidden:flags.0?true color_id:int colors:flags.1?help.Kizupimar dark_colors:flags.2?help.Kizupimar channel_min_level:flags.3?int group_min_level:flags.4?int = help.Gasurida;

help.peerColorsNotModified#2ba1f5ce = help.Demusuke;
help.peerColors#f8ed08 hash:int colors:Vector<help.Gasurida> = help.Demusuke;

storyReaction#6090d6d5 peer_id:Neritelik date:int reaction:Zobegalo = Beterogu;
storyReactionPublicForward#bbab2643 message:Lozavezu = Beterogu;
storyReactionPublicRepost#cfcd0f13 peer_id:Neritelik story:Lelaki = Beterogu;

stories.storyReactionsList#aa5f789c flags:# count:int reactions:Vector<Beterogu> chats:Vector<Muguzevi> users:Vector<Peranupu> next_offset:flags.0?string = stories.Ginikono;

savedDialog#bd87cb6c flags:# pinned:flags.2?true peer:Neritelik top_message:int = Pagulo;
monoForumDialog#64407ea7 flags:# unread_mark:flags.3?true nopaid_messages_exception:flags.4?true peer:Neritelik top_message:int read_inbox_max_id:int read_outbox_max_id:int unread_count:int unread_reactions_count:int draft:flags.1?Vutirufop = Pagulo;

messages.savedDialogs#f83ae221 dialogs:Vector<Pagulo> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Sizapirok;
messages.savedDialogsSlice#44ba9dd9 count:int dialogs:Vector<Pagulo> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Sizapirok;
messages.savedDialogsNotModified#c01f6fe8 count:int = messages.Sizapirok;

savedReactionTag#cb6ff828 flags:# reaction:Zobegalo title:flags.0?string count:int = Vifodevo;

messages.savedReactionTagsNotModified#889b59ef = messages.Subika;
messages.savedReactionTags#3259950a tags:Vector<Vifodevo> hash:long = messages.Subika;

outboxReadDate#3bb842ac date:int = Sarolobuz;

smsjobs.eligibleToJoin#dc8b44cf terms_url:string monthly_sent_sms:int = smsjobs.Rifibogog;

smsjobs.status#2aee9191 flags:# allow_international:flags.0?true recent_sent:int recent_since:int recent_remains:int total_sent:int total_since:int last_gift_slug:flags.1?string terms_url:string = smsjobs.Fadulirok;

smsJob#e6a1eeb8 job_id:string phone_number:string text:string = Dasazol;

businessWeeklyOpen#120b1ab9 start_minute:int end_minute:int = Banede;

businessWorkHours#8c92b098 flags:# open_now:flags.0?true timezone_id:string weekly_open:Vector<Banede> = Rifozirap;

businessLocation#ac5c1af7 flags:# geo_point:flags.0?Zibimagev address:string = Zufakozol;

inputBusinessRecipients#6f8b32aa flags:# existing_chats:flags.0?true new_chats:flags.1?true contacts:flags.2?true non_contacts:flags.3?true exclude_selected:flags.5?true users:flags.4?Vector<Memumope> = Genatepu;

businessRecipients#21108ff7 flags:# existing_chats:flags.0?true new_chats:flags.1?true contacts:flags.2?true non_contacts:flags.3?true exclude_selected:flags.5?true users:flags.4?Vector<long> = Rezupaf;

businessAwayMessageScheduleAlways#c9b9e2b9 = Maduvim;
businessAwayMessageScheduleOutsideWorkHours#c3f2f501 = Maduvim;
businessAwayMessageScheduleCustom#cc4d9ecc start_date:int end_date:int = Maduvim;

inputBusinessGreetingMessage#194cb3b shortcut_id:int recipients:Genatepu no_activity_days:int = Pupesu;

businessGreetingMessage#e519abab shortcut_id:int recipients:Rezupaf no_activity_days:int = Mivupaz;

inputBusinessAwayMessage#832175e0 flags:# offline_only:flags.0?true shortcut_id:int schedule:Maduvim recipients:Genatepu = Sagidedo;

businessAwayMessage#ef156a5c flags:# offline_only:flags.0?true shortcut_id:int schedule:Maduvim recipients:Rezupaf = Remefakup;

timezone#ff9289f5 id:string name:string utc_offset:int = Konudi;

help.timezonesListNotModified#970708cc = help.Dafadet;
help.timezonesList#7b74ed71 timezones:Vector<Konudi> hash:int = help.Dafadet;

quickReply#697102b shortcut_id:int shortcut:string top_message:int count:int = Bipido;

inputQuickReplyShortcut#24596d41 shortcut:string = Buvedem;
inputQuickReplyShortcutId#1190cf1 shortcut_id:int = Buvedem;

messages.quickReplies#c68d6695 quick_replies:Vector<Bipido> messages:Vector<Lozavezu> chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Lufimonin;
messages.quickRepliesNotModified#5f91eb5b = messages.Lufimonin;

connectedBot#33ed001 flags:# bot_id:long recipients:Kodozig rights:Pevezib device:flags.0?string date:flags.1?int location:flags.2?string = Nefikole;

account.connectedBots#17d7f87b connected_bots:Vector<Nefikole> users:Vector<Peranupu> = account.Sogaber;

messages.dialogFilters#2ad93719 flags:# tags_enabled:flags.0?true filters:Vector<Vutesiv> = messages.Tavakem;

birthday#6c8e1e06 flags:# day:int month:int year:flags.0?int = Firelug;

botBusinessConnection#8f34b2f5 flags:# disabled:flags.1?true connection_id:string user_id:long dc_id:int date:int rights:flags.2?Pevezib = Pazaponi;

inputBusinessIntro#9c469cd flags:# title:string description:string sticker:flags.0?Zimutar = Tedokaf;

businessIntro#5a0a066d flags:# title:string description:string sticker:flags.0?Lasumiro = Zobopakas;

messages.myStickers#faff629d count:int sets:Vector<Mirorit> = messages.Senimum;

inputCollectibleUsername#e39460a9 username:string = Kimapamu;
inputCollectiblePhone#a2e214a4 phone:string = Kimapamu;

fragment.collectibleInfo#6ebdff91 purchase_date:int currency:string amount:long crypto_currency:string crypto_amount:long url:string = fragment.Novuruvof;

inputBusinessBotRecipients#c4e5921e flags:# existing_chats:flags.0?true new_chats:flags.1?true contacts:flags.2?true non_contacts:flags.3?true exclude_selected:flags.5?true users:flags.4?Vector<Memumope> exclude_users:flags.6?Vector<Memumope> = Ginagigom;

businessBotRecipients#b88cf373 flags:# existing_chats:flags.0?true new_chats:flags.1?true contacts:flags.2?true non_contacts:flags.3?true exclude_selected:flags.5?true users:flags.4?Vector<long> exclude_users:flags.6?Vector<long> = Kodozig;

contactBirthday#1d998733 contact_id:long birthday:Firelug = Megivog;

contacts.contactBirthdays#114ff30d contacts:Vector<Megivog> users:Vector<Peranupu> = contacts.Pisobapot;

missingInvitee#628c9224 flags:# premium_would_allow_invite:flags.0?true premium_required_for_pm:flags.1?true user_id:long = Rekipuza;

messages.invitedUsers#7f5defa6 updates:Satiri missing_invitees:Vector<Rekipuza> = messages.Nodidelal;

inputBusinessChatLink#11679fa7 flags:# message:string entities:flags.0?Vector<Paruzofur> title:flags.1?string = Butago;

businessChatLink#b4ae666f flags:# link:string message:string entities:flags.0?Vector<Paruzofur> title:flags.1?string views:int = Pavubile;

account.businessChatLinks#ec43a2d1 links:Vector<Pavubile> chats:Vector<Muguzevi> users:Vector<Peranupu> = account.Lafovet;

account.resolvedBusinessChatLinks#9a23af21 flags:# peer:Neritelik message:string entities:flags.0?Vector<Paruzofur> chats:Vector<Muguzevi> users:Vector<Peranupu> = account.Bikerugo;

requestedPeerUser#d62ff46a flags:# user_id:long first_name:flags.0?string last_name:flags.0?string username:flags.1?string photo:flags.2?Potekusa = Mamufipe;
requestedPeerChat#7307544f flags:# chat_id:long title:flags.0?string photo:flags.2?Potekusa = Mamufipe;
requestedPeerChannel#8ba403e4 flags:# channel_id:long title:flags.0?string username:flags.1?string photo:flags.2?Potekusa = Mamufipe;

sponsoredMessageReportOption#430d3150 text:string option:bytes = Vikakite;

channels.sponsoredMessageReportResultChooseOption#846f9e42 title:string options:Vector<Vikakite> = channels.Legefizi;
channels.sponsoredMessageReportResultAdsHidden#3e3bcf2f = channels.Legefizi;
channels.sponsoredMessageReportResultReported#ad798849 = channels.Legefizi;

reactionNotificationsFromContacts#bac3a61a = Pemipalik;
reactionNotificationsFromAll#4b9e22a0 = Pemipalik;

reactionsNotifySettings#71e4ea58 flags:# messages_notify_from:flags.0?Pemipalik stories_notify_from:flags.1?Pemipalik poll_votes_notify_from:flags.2?Pemipalik sound:Lefako show_previews:Bool = Badofaz;

availableEffect#93c3e27e flags:# premium_required:flags.2?true id:long emoticon:string static_icon_id:flags.0?long effect_sticker_id:long effect_animation_id:flags.1?long = Kadipes;

messages.availableEffectsNotModified#d1ed9a5b = messages.Neduveb;
messages.availableEffects#bddb616e hash:int effects:Vector<Kadipes> documents:Vector<Lasumiro> = messages.Neduveb;

factCheck#b89bfccf flags:# need_check:flags.0?true country:flags.1?string text:flags.1?Norebap hash:long = Pokokeref;

starsTransactionPeerUnsupported#95f2bfe4 = Komokus;
starsTransactionPeerAppStore#b457b375 = Komokus;
starsTransactionPeerPlayMarket#7b560a0b = Komokus;
starsTransactionPeerPremiumBot#250dbaf8 = Komokus;
starsTransactionPeerFragment#e92fd902 = Komokus;
starsTransactionPeer#d80da15d peer:Neritelik = Komokus;
starsTransactionPeerAds#60682812 = Komokus;
starsTransactionPeerAPI#f9677aad = Komokus;

starsTopupOption#bd915c0 flags:# extended:flags.1?true stars:long store_product:flags.0?string currency:string amount:long = Mevemut;

starsTransaction#13659eb0 flags:# refund:flags.3?true pending:flags.4?true failed:flags.6?true gift:flags.10?true reaction:flags.11?true stargift_upgrade:flags.18?true business_transfer:flags.21?true stargift_resale:flags.22?true posts_search:flags.24?true stargift_prepaid_upgrade:flags.25?true stargift_drop_original_details:flags.26?true phonegroup_message:flags.27?true stargift_auction_bid:flags.28?true offer:flags.29?true id:string amount:Rorune date:int peer:Komokus title:flags.0?string description:flags.1?string photo:flags.2?Makukiz transaction_date:flags.5?int transaction_url:flags.5?string bot_payload:flags.7?bytes msg_id:flags.8?int extended_media:flags.9?Vector<Nugapebes> subscription_period:flags.12?int giveaway_post_id:flags.13?int stargift:flags.14?Nenatuti floodskip_number:flags.15?int starref_commission_permille:flags.16?int starref_peer:flags.17?Neritelik starref_amount:flags.17?Rorune paid_messages:flags.19?int premium_gift_months:flags.20?int ads_proceeds_from_date:flags.23?int ads_proceeds_to_date:flags.23?int = Zavebatin;

payments.starsStatus#6c9ce8ed flags:# balance:Rorune subscriptions:flags.1?Vector<Zikota> subscriptions_next_offset:flags.2?string subscriptions_missing_balance:flags.4?long history:flags.3?Vector<Zavebatin> next_offset:flags.0?string chats:Vector<Muguzevi> users:Vector<Peranupu> = payments.Seduteku;

foundStory#e87acbc0 peer:Neritelik story:Lelaki = Katisa;

stories.foundStories#e2de7737 flags:# count:int stories:Vector<Katisa> next_offset:flags.0?string chats:Vector<Muguzevi> users:Vector<Peranupu> = stories.Botugasil;

geoPointAddress#de4c5d93 flags:# country_iso2:string state:flags.0?string city:flags.1?string street:flags.2?string = Tanuliseg;

starsRevenueStatus#febe5491 flags:# withdrawal_enabled:flags.0?true current_balance:Rorune available_balance:Rorune overall_revenue:Rorune next_withdrawal_at:flags.1?int = Zozofe;

payments.starsRevenueStats#6c207376 flags:# top_hours_graph:flags.0?Sodege revenue_graph:Sodege status:Zozofe usd_rate:double = payments.Sikupate;

payments.starsRevenueWithdrawalUrl#1dab80b7 url:string = payments.Vapuge;

payments.starsRevenueAdsAccountUrl#394e7f21 url:string = payments.Takodepet;

inputStarsTransaction#206ae6d1 flags:# refund:flags.0?true id:string = Bekadi;

starsGiftOption#5e0589f1 flags:# extended:flags.1?true stars:long store_product:flags.0?string currency:string amount:long = Lofali;

bots.popularAppBots#1991b13b flags:# next_offset:flags.0?string users:Vector<Peranupu> = bots.Dakegof;

botPreviewMedia#23e91ba3 date:int media:Nugapebes = Vodivuge;

bots.previewInfo#ca71d64 media:Vector<Vodivuge> lang_codes:Vector<string> = bots.Vutozibad;

starsSubscriptionPricing#5416d58 period:int amount:long = Dimukuru;

starsSubscription#2e6eab1a flags:# canceled:flags.0?true can_refulfill:flags.1?true missing_balance:flags.2?true bot_canceled:flags.7?true id:string peer:Neritelik until_date:int pricing:Dimukuru chat_invite_hash:flags.3?string title:flags.4?string photo:flags.5?Makukiz invoice_slug:flags.6?string = Zikota;

messageReactor#4ba3a95a flags:# top:flags.0?true my:flags.1?true anonymous:flags.2?true peer_id:flags.3?Neritelik count:int = Matumebof;

starsGiveawayOption#94ce852a flags:# extended:flags.0?true default:flags.1?true stars:long yearly_boosts:int store_product:flags.2?string currency:string amount:long winners:Vector<Kasopezep> = Tememam;

starsGiveawayWinnersOption#54236209 flags:# default:flags.0?true users:int per_user_stars:long = Kasopezep;

starGift#313a9547 flags:# limited:flags.0?true sold_out:flags.1?true birthday:flags.2?true require_premium:flags.7?true limited_per_user:flags.8?true peer_color_available:flags.10?true auction:flags.11?true id:long sticker:Lasumiro stars:long availability_remains:flags.0?int availability_total:flags.0?int availability_resale:flags.4?long convert_stars:long first_sale_date:flags.1?int last_sale_date:flags.1?int upgrade_stars:flags.3?long resell_min_stars:flags.4?long title:flags.5?string released_by:flags.6?Neritelik per_user_total:flags.8?int per_user_remains:flags.8?int locked_until_date:flags.9?int auction_slug:flags.11?string gifts_per_round:flags.11?int auction_start_date:flags.11?int upgrade_variants:flags.12?int background:flags.13?Rasogu = Nenatuti;
starGiftUnique#85f0a9cd flags:# require_premium:flags.6?true resale_ton_only:flags.7?true theme_available:flags.9?true burned:flags.14?true crafted:flags.15?true id:long gift_id:long title:string slug:string num:int owner_id:flags.0?Neritelik owner_name:flags.1?string owner_address:flags.2?string attributes:Vector<Melabuk> availability_issued:int availability_total:int gift_address:flags.3?string resell_amount:flags.4?Vector<Rorune> released_by:flags.5?Neritelik value_amount:flags.8?long value_currency:flags.8?string value_usd_amount:flags.8?long theme_peer:flags.10?Neritelik peer_color:flags.11?Rurariguf host_id:flags.12?Neritelik offer_min_stars:flags.13?int craft_chance_permille:flags.16?int = Nenatuti;

payments.starGiftsNotModified#a388a368 = payments.Degidu;
payments.starGifts#2ed82995 hash:int gifts:Vector<Nenatuti> chats:Vector<Muguzevi> users:Vector<Peranupu> = payments.Degidu;

messageReportOption#7903e3d9 text:string option:bytes = Gepesi;

reportResultChooseOption#f0e4e0b6 title:string options:Vector<Gepesi> = Mivogor;
reportResultAddComment#6f09ac31 flags:# optional:flags.0?true option:bytes = Mivogor;
reportResultReported#8db33c4b = Mivogor;

messages.botPreparedInlineMessage#8ecf0511 id:string expire_date:int = messages.Kitudu;

messages.preparedInlineMessage#ff57708d query_id:long result:Legefa peer_types:Vector<Nirovim> cache_time:int users:Vector<Peranupu> = messages.Gizeda;

botAppSettings#c99b1950 flags:# placeholder_path:flags.0?bytes background_color:flags.1?int background_dark_color:flags.2?int header_color:flags.3?int header_dark_color:flags.4?int = Vogonuf;

starRefProgram#dd0c66f2 flags:# bot_id:long commission_permille:int duration_months:flags.0?int end_date:flags.1?int daily_revenue_per_user:flags.2?Rorune = Disuram;

connectedBotStarRef#19a13f71 flags:# revoked:flags.1?true url:string date:int bot_id:long commission_permille:int duration_months:flags.0?int participants:long revenue:long = Sinipa;

payments.connectedStarRefBots#98d5ea1d count:int connected_bots:Vector<Sinipa> users:Vector<Peranupu> = payments.Fapuzo;

payments.suggestedStarRefBots#b4d5d859 flags:# count:int suggested_bots:Vector<Disuram> users:Vector<Peranupu> next_offset:flags.0?string = payments.Pegata;

starsAmount#bbb6b4a3 amount:long nanos:int = Rorune;
starsTonAmount#74aee3e0 amount:long = Rorune;

messages.foundStickersNotModified#6010c534 flags:# next_offset:flags.0?int = messages.Bevamav;
messages.foundStickers#82c9e290 flags:# next_offset:flags.0?int hash:long stickers:Vector<Lasumiro> = messages.Bevamav;

botVerifierSettings#a12aefff flags:# can_modify_custom_description:flags.1?true icon:long company:string custom_description:flags.0?Norebap = Manido;

botVerification#f72e0ed9 bot_id:long icon:long description:Norebap = Duvebite;

starGiftAttributeModel#565251e2 flags:# crafted:flags.0?true name:string document:Lasumiro rarity:Bifufur = Melabuk;
starGiftAttributePattern#4e7085ea name:string document:Lasumiro rarity:Bifufur = Melabuk;
starGiftAttributeBackdrop#9f2504e4 name:string backdrop_id:int center_color:int edge_color:int pattern_color:int text_color:int rarity:Bifufur = Melabuk;
starGiftAttributeOriginalDetails#e0bff26c flags:# sender_id:flags.0?Neritelik recipient_id:Neritelik date:int message:flags.1?Norebap = Melabuk;

payments.starGiftUpgradePreview#3de1dfed sample_attributes:Vector<Melabuk> prices:Vector<Davedaki> next_prices:Vector<Davedaki> = payments.Garavaril;

users.users#62d706b8 users:Vector<Peranupu> = users.Tuzabib;
users.usersSlice#315a4974 count:int users:Vector<Peranupu> = users.Tuzabib;

payments.uniqueStarGift#416c56e8 gift:Nenatuti chats:Vector<Muguzevi> users:Vector<Peranupu> = payments.Rivivosig;

messages.webPagePreview#8c9a88ac media:Nugapebes chats:Vector<Muguzevi> users:Vector<Peranupu> = messages.Pofeso;

savedStarGift#41df43fc flags:# name_hidden:flags.0?true unsaved:flags.5?true refunded:flags.9?true can_upgrade:flags.10?true pinned_to_top:flags.12?true upgrade_separate:flags.17?true from_id:flags.1?Neritelik date:int gift:Nenatuti message:flags.2?Norebap msg_id:flags.3?int saved_id:flags.11?long convert_stars:flags.4?long upgrade_stars:flags.6?long can_export_at:flags.7?int transfer_stars:flags.8?long can_transfer_at:flags.13?int can_resell_at:flags.14?int collection_id:flags.15?Vector<int> prepaid_upgrade_hash:flags.16?string drop_original_details_stars:flags.18?long gift_num:flags.19?int can_craft_at:flags.20?int = Pekadav;

payments.savedStarGifts#95f389b1 flags:# count:int chat_notifications_enabled:flags.1?Bool gifts:Vector<Pekadav> next_offset:flags.0?string chats:Vector<Muguzevi> users:Vector<Peranupu> = payments.Malobu;

inputSavedStarGiftUser#69279795 msg_id:int = Ributed;
inputSavedStarGiftChat#f101aa7f peer:Gobodo saved_id:long = Ributed;
inputSavedStarGiftSlug#2085c238 slug:string = Ributed;

payments.starGiftWithdrawalUrl#84aa3a9c url:string = payments.Zofasid;

paidReactionPrivacyDefault#206ad49e = Bepodadi;
paidReactionPrivacyAnonymous#1f0c1ad9 = Bepodadi;
paidReactionPrivacyPeer#dc6cfcf0 peer:Gobodo = Bepodadi;

account.paidMessagesRevenue#1e109708 stars_amount:long = account.Tifozoram;

requirementToContactEmpty#50a9839 = Gimitasal;
requirementToContactPremium#e581e4e9 = Gimitasal;
requirementToContactPaidMessages#b4f67e93 stars_amount:long = Gimitasal;

businessBotRights#a0624cf7 flags:# reply:flags.0?true read_messages:flags.1?true delete_sent_messages:flags.2?true delete_received_messages:flags.3?true edit_name:flags.4?true edit_bio:flags.5?true edit_profile_photo:flags.6?true edit_username:flags.7?true view_gifts:flags.8?true sell_gifts:flags.9?true change_gift_settings:flags.10?true transfer_and_upgrade_gifts:flags.11?true transfer_stars:flags.12?true manage_stories:flags.13?true = Pevezib;

disallowedGiftsSettings#71f276c4 flags:# disallow_unlimited_stargifts:flags.0?true disallow_limited_stargifts:flags.1?true disallow_unique_stargifts:flags.2?true disallow_premium_gifts:flags.3?true disallow_stargifts_from_channels:flags.4?true = Nibusuko;

sponsoredPeer#c69708d3 flags:# random_id:bytes peer:Neritelik sponsor_info:flags.0?string additional_info:flags.1?string = Mefuladus;

contacts.sponsoredPeersEmpty#ea32b4b1 = contacts.Nuneregi;
contacts.sponsoredPeers#eb032884 peers:Vector<Mefuladus> chats:Vector<Muguzevi> users:Vector<Peranupu> = contacts.Nuneregi;

starGiftAttributeIdModel#48aaae3c document_id:long = Sopege;
starGiftAttributeIdPattern#4a162433 document_id:long = Sopege;
starGiftAttributeIdBackdrop#1f01c757 backdrop_id:int = Sopege;

starGiftAttributeCounter#2eb1b658 attribute:Sopege count:int = Mazebobo;

payments.resaleStarGifts#947a12df flags:# count:int gifts:Vector<Nenatuti> next_offset:flags.0?string attributes:flags.1?Vector<Melabuk> attributes_hash:flags.1?long chats:Vector<Muguzevi> counters:flags.2?Vector<Mazebobo> users:Vector<Peranupu> = payments.Zagalo;

stories.canSendStoryCount#c387c04e count_remains:int = stories.Velakunog;

pendingSuggestion#e7e82e12 suggestion:string title:Norebap description:Norebap url:string = Visukip;

todoItem#cba9a52f id:int title:Norebap = Disigu;

todoList#49b92a26 flags:# others_can_append:flags.0?true others_can_complete:flags.1?true title:Norebap list:Vector<Disigu> = Vuzube;

todoCompletion#221bb5e4 id:int completed_by:Neritelik date:int = Firugun;

suggestedPost#e8e37e5 flags:# accepted:flags.1?true rejected:flags.2?true price:flags.3?Rorune schedule_date:flags.0?int = Rugamafu;

starsRating#1b0e4f07 flags:# level:int current_level_stars:long stars:long next_level_stars:flags.0?long = Luradoti;

starGiftCollection#9d6b13b0 flags:# collection_id:int title:string icon:flags.0?Lasumiro gifts_count:int hash:long = Gabobuk;

payments.starGiftCollectionsNotModified#a0ba4f17 = payments.Bilofiliv;
payments.starGiftCollections#8a2932f3 collections:Vector<Gabobuk> = payments.Bilofiliv;

storyAlbum#9325705a flags:# album_id:int title:string icon_photo:flags.0?Potekusa icon_video:flags.1?Lasumiro = Porone;

stories.albumsNotModified#564edaeb = stories.Basezakal;
stories.albums#c3987a3a hash:long albums:Vector<Porone> = stories.Basezakal;

searchPostsFlood#3e0b5b6a flags:# query_is_free:flags.0?true total_daily:int remains:int wait_till:flags.1?int stars_amount:long = Zagazid;

payments.uniqueStarGiftValueInfo#512fe446 flags:# last_sale_on_fragment:flags.1?true value_is_average:flags.6?true currency:string value:long initial_sale_date:int initial_sale_stars:long initial_sale_price:long last_sale_date:flags.0?int last_sale_price:flags.0?long floor_price:flags.2?long average_price:flags.3?long listed_count:flags.4?int fragment_listed_count:flags.5?int fragment_listed_url:flags.5?string = payments.Kodugi;

profileTabPosts#b98cd696 = Rakakori;
profileTabGifts#4d4bd46a = Rakakori;
profileTabMedia#72c64955 = Rakakori;
profileTabFiles#ab339c00 = Rakakori;
profileTabMusic#9f27d26e = Rakakori;
profileTabVoice#e477092e = Rakakori;
profileTabLinks#d3656499 = Rakakori;
profileTabGifs#a2c0f695 = Rakakori;

users.savedMusicNotModified#e3878aa4 count:int = users.Damopogit;
users.savedMusic#34a2f297 count:int documents:Vector<Lasumiro> = users.Damopogit;

account.savedMusicIdsNotModified#4fc81d6e = account.Losusuto;
account.savedMusicIds#998d6636 ids:Vector<long> = account.Losusuto;

payments.checkCanSendGiftResultOk#374fa7ad = payments.Tusotuvap;
payments.checkCanSendGiftResultFail#d5e58274 reason:Norebap = payments.Tusotuvap;

inputChatThemeEmpty#83268483 = Runilol;
inputChatTheme#c93de95c emoticon:string = Runilol;
inputChatThemeUniqueGift#87e5dfe4 slug:string = Runilol;

starGiftUpgradePrice#99ea331d date:int upgrade_stars:long = Davedaki;

groupCallMessage#1a8afc7e flags:# from_admin:flags.1?true id:int from_id:Neritelik date:int message:Norebap paid_message_stars:flags.0?long = Divobivam;

groupCallDonor#ee430c85 flags:# top:flags.0?true my:flags.1?true peer_id:flags.3?Neritelik stars:long = Bagobafuz;

phone.groupCallStars#9d1dbd26 total_stars:long top_donors:Vector<Bagobafuz> chats:Vector<Muguzevi> users:Vector<Peranupu> = phone.Ragesep;

recentStory#711d692d flags:# live:flags.0?true max_id:flags.1?int = Kefado;

auctionBidLevel#310240cc pos:int amount:long date:int = Giveku;

starGiftAuctionStateNotModified#fe333952 = Pesinibal;
starGiftAuctionState#771a4e66 version:int start_date:int end_date:int min_bid_amount:long bid_levels:Vector<Giveku> top_bidders:Vector<long> next_round_at:int last_gift_num:int gifts_left:int current_round:int total_rounds:int rounds:Vector<Sakofezo> = Pesinibal;
starGiftAuctionStateFinished#972dabbf flags:# start_date:int end_date:int average_price:long listed_count:flags.0?int fragment_listed_count:flags.1?int fragment_listed_url:flags.1?string = Pesinibal;

starGiftAuctionUserState#2eeed1c4 flags:# returned:flags.1?true bid_amount:flags.0?long bid_date:flags.0?int min_bid_amount:flags.0?long bid_peer:flags.0?Neritelik acquired_count:int = Susipu;

payments.starGiftAuctionState#6b39f4ec gift:Nenatuti state:Pesinibal user_state:Susipu timeout:int users:Vector<Peranupu> chats:Vector<Muguzevi> = payments.Fesigorum;

starGiftAuctionAcquiredGift#42b00348 flags:# name_hidden:flags.0?true peer:Neritelik date:int bid_amount:long round:int pos:int message:flags.1?Norebap gift_num:flags.2?int = Pibilebel;

payments.starGiftAuctionAcquiredGifts#7d5bd1f0 gifts:Vector<Pibilebel> users:Vector<Peranupu> chats:Vector<Muguzevi> = payments.Mitatol;

starGiftActiveAuctionState#d31bc45d gift:Nenatuti state:Pesinibal user_state:Susipu = Vetifutu;

payments.starGiftActiveAuctionsNotModified#db33dad0 = payments.Fupuki;
payments.starGiftActiveAuctions#aef6abbc auctions:Vector<Vetifutu> users:Vector<Peranupu> chats:Vector<Muguzevi> = payments.Fupuki;

inputStarGiftAuction#2e16c98 gift_id:long = Fosimo;
inputStarGiftAuctionSlug#7ab58308 slug:string = Fosimo;

passkey#98613ebf flags:# id:string name:string date:int software_emoji_id:flags.0?long last_usage_date:flags.1?int = Kogubu;

account.passkeys#f8e0aa1c passkeys:Vector<Kogubu> = account.Videmur;

account.passkeyRegistrationOptions#e16b5ce1 options:Kafagu = account.Girame;

auth.passkeyLoginOptions#e2037789 options:Kafagu = auth.Disamofo;

inputPasskeyResponseRegister#3e63935c client_data:Kafagu attestation_data:bytes = Sifezom;
inputPasskeyResponseLogin#c31fc14a client_data:Kafagu authenticator_data:bytes signature:bytes user_handle:string = Sifezom;

inputPasskeyCredentialPublicKey#3c27b78f id:string raw_id:string response:Sifezom = Sefunogus;

starGiftBackground#aff56398 center_color:int edge_color:int text_color:int = Rasogu;

starGiftAuctionRound#3aae0528 num:int duration:int = Sakofezo;
starGiftAuctionRoundExtendable#aa021e5 num:int duration:int extend_top:int extend_window:int = Sakofezo;

payments.starGiftUpgradeAttributes#46c6e36f attributes:Vector<Melabuk> = payments.Bukiro;

messages.emojiGameOutcome#da2ad647 seed:bytes stake_ton_amount:long ton_amount:long = messages.Losereno;

messages.emojiGameUnavailable#59e65335 = messages.Futufus;
messages.emojiGameDiceInfo#44e56023 flags:# game_hash:string prev_stake:long current_streak:int params:Vector<int> plays_left:flags.0?int = messages.Futufus;

starGiftAttributeRarity#36437737 permille:int = Bifufur;
starGiftAttributeRarityUncommon#dbce6389 = Bifufur;
starGiftAttributeRarityRare#f08d516b = Bifufur;
starGiftAttributeRarityEpic#78fbf3a8 = Bifufur;
starGiftAttributeRarityLegendary#cef7e7a8 = Bifufur;

keyboardButtonStyle#4fdd3430 flags:# bg_primary:flags.0?true bg_danger:flags.1?true bg_success:flags.2?true icon:flags.3?long = Folubap;

inputMessageReadMetric#402b4495 msg_id:int view_id:long time_in_view_ms:int active_time_in_view_ms:int height_to_viewport_ratio_permille:int seen_range_ratio_permille:int = Gafemeluk;

bots.exportedBotToken#3c60b621 token:string = bots.Litudu;

bots.requestedButton#f13bbcd7 webapp_req_id:string = bots.Ralunev;

messages.composedMessageWithAI#90d7adfa flags:# result_text:Norebap diff_text:flags.0?Norebap = messages.Fipopep;

stats.pollStats#2999beed votes_graph:Sodege = stats.Nupapidum;

inputAiComposeToneDefault#1fe9a9bf tone:string = Vorezu;
inputAiComposeToneID#773c080 id:long access_hash:long = Vorezu;
inputAiComposeToneSlug#1fa01357 slug:string = Vorezu;
inputAiComposeToneSingleUse#e0c35af custom_prompt:string = Vorezu;

aiComposeTone#cff63ea9 flags:# creator:flags.0?true id:long access_hash:long slug:string title:string emoji_id:flags.1?long prompt:flags.4?string installs_count:flags.2?int author_id:flags.3?long example_english:flags.5?Varegod = Vumodo;
aiComposeToneDefault#9bad6414 tone:string emoji_id:long title:string = Vumodo;

aicompose.tonesNotModified#c1f46103 = aicompose.Zanuvimol;
aicompose.tones#6c9d0efe hash:long tones:Vector<Vumodo> users:Vector<Peranupu> = aicompose.Zanuvimol;

aiComposeToneExample#f1d628ec from:Norebap to:Norebap = Varegod;

bots.accessSettings#dd1fbf93 flags:# restricted:flags.0?true add_users:flags.1?Vector<Peranupu> = bots.Tugegas;

messages.chatInviteJoinResultOk#445663a7 updates:Satiri = messages.Sibuze;
messages.chatInviteJoinResultWebView#61ca29d3 bot_id:long query_id:long users:Vector<Peranupu> = messages.Sibuze;

joinChatBotResultApproved#ae152a69 = Konori;
joinChatBotResultDeclined#efa0194 = Konori;
joinChatBotResultQueued#98a3a840 = Konori;
joinChatBotResultWebView#d6e3b813 url:string = Konori;

webDomainException#933ca597 flags:# domain:string url:string title:string favicon:flags.0?long = Bagoti;

account.webBrowserSettingsNotModified#c31c8f4e = account.Rufevez;
account.webBrowserSettings#79eb8cb3 flags:# open_external_browser:flags.0?true display_close_button:flags.1?true external_exceptions:Vector<Bagoti> inapp_exceptions:Vector<Bagoti> hash:long = account.Rufevez;

inputRichFilePhoto#9b00622b id:string photo:Sosusosid = Vudevebir;
inputRichFileDocument#83281dbd id:string document:Zimutar = Vudevebir;

inputRichMessage#e4c449fc flags:# rtl:flags.0?true noautolink:flags.1?true blocks:Vector<Bagavuvu> photos:flags.2?Vector<Sosusosid> documents:flags.3?Vector<Zimutar> users:flags.4?Vector<Memumope> = Tivavoba;
inputRichMessageHTML#dacb836a flags:# rtl:flags.0?true noautolink:flags.1?true html:string files:flags.2?Vector<Vudevebir> = Tivavoba;
inputRichMessageMarkdown#4b572c flags:# rtl:flags.0?true noautolink:flags.1?true markdown:string files:flags.2?Vector<Vudevebir> = Tivavoba;

richMessage#baf39d8b flags:# rtl:flags.0?true part:flags.1?true blocks:Vector<Bagavuvu> photos:Vector<Potekusa> documents:Vector<Lasumiro> = Tifelu;

communityPeer#76141ebd flags:# can_view_history:flags.2?true visible:flags.0?Bool peer:Neritelik = Zifavoki;

communityPeerRequest#7beafa85 flags:# visible:flags.0?true peer:Neritelik requested_by:long date:int = Sedisapiz;

communities.peerLinkRequests#2244afad flags:# total_count:int requests:Vector<Sedisapiz> next_offset:flags.0?string chats:Vector<Muguzevi> users:Vector<Peranupu> = communities.Modupu;

ephemeralMessage#dd27bee9 flags:# out:flags.0?true welcome_template:flags.5?true invert_media:flags.7?true noforwards:flags.12?true id:int from_id:Neritelik peer_id:flags.9?Neritelik receiver_id:long top_msg_id:flags.1?int date:int message:string entities:flags.2?Vector<Paruzofur> media:flags.3?Nugapebes reply_markup:flags.4?Dudipe reply_to:flags.6?Zevekere rich_message:flags.8?Tifelu chat_instance:flags.10?long anchor_msg_id:flags.11?int = Sibatesiv;

communities.participantJoinedChats#8d78512a creator_chat_ids:Vector<long> joined_chat_ids:Vector<long> chats:Vector<Muguzevi> users:Vector<Peranupu> = communities.Dezabolan;

messages.translatedRichMessage#4203998f result:Vector<Tifelu> = messages.Pedulibav;

messages.composedRichMessageWithAI#4c4537c8 result:Tifelu = messages.Rabefopo;

buttonTypeDefault#c9dd90e9 = Somono;
buttonTypeRequestPhone#df3d36f9 = Somono;
buttonTypeRequestGeoLocation#9beee140 = Somono;
buttonTypeRequestPoll#aacfff84 flags:# quiz:flags.0?Bool = Somono;
buttonTypeRequestPeer#4f58a237 flags:# button_id:int peer_type:Dakusekat max_quantity:int = Somono;
inputButtonTypeRequestPeer#3fe268fe flags:# name_requested:flags.0?true username_requested:flags.1?true photo_requested:flags.2?true button_id:int peer_type:Dakusekat max_quantity:int = Somono;
buttonTypeSimpleWebView#c01a597a url:string = Somono;

inlineButtonTypeUrl#eca4f8d4 url:string = Devuritub;
inlineButtonTypeUrlAuth#bfd02da2 flags:# fwd_text:flags.0?string url:string button_id:int = Devuritub;
inputInlineButtonTypeUrlAuth#9961bcb4 flags:# request_write_access:flags.0?true fwd_text:flags.1?string url:string bot:flags.2?Memumope = Devuritub;
inlineButtonTypeWebView#3bcab5b4 url:string = Devuritub;
inlineButtonTypeCallback#2955bc38 flags:# requires_password:flags.0?true data:bytes = Devuritub;
inlineButtonTypeGame#5cd3709d = Devuritub;
inlineButtonTypeBuy#48bad7a5 = Devuritub;
inlineButtonTypeSwitchInline#93773ff5 flags:# same_peer:flags.0?true query:string peer_types:flags.1?Vector<Nirovim> = Devuritub;
inlineButtonTypeUserProfile#3fa33fcf user_id:long = Devuritub;
inputInlineButtonTypeUserProfile#53f3ce5a user_id:Memumope = Devuritub;
inlineButtonTypeCopy#b41d3272 copy_text:string = Devuritub;
inlineButtonTypeDisabled#a438619d = Devuritub;

keyboardInlineButton#11c1a322 flags:# style:flags.10?Folubap text:string type:Devuritub = Zasuvo;

keyboardInlineButtonRow#19420af6 buttons:Vector<Zasuvo> = Bodotaki;

richButtonStyle#3c610bd flags:# bg_primary:flags.0?true bg_danger:flags.1?true bg_success:flags.2?true link:flags.3?true = Vikovas;

pageButton#692a5488 flags:# text:Libuza type:Devuritub style:flags.0?Vikovas = Dafibinud;

ephemeral.welcomeMessagesNotModified#59ffdb31 = ephemeral.Lirile;
ephemeral.welcomeMessages#104fc872 hash:long messages:Vector<Sibatesiv> = ephemeral.Lirile;

currencyRate#30d9743c currency:string rate:double = Garefo;

payments.currencyRates#bbcce4c2 rates:Vector<Garefo> = payments.Fagitamop;

toncenter.apiResponse#ac8dfe19 response:Kafagu = toncenter.Zerubufak;

toncenter.streamingUrl#19887601 url:string expires:int = toncenter.Tovubifu;

onrampMethodAvailability#9ec8c6a8 flags:# available:flags.0?true payment_method:string = Livenolo;

onrampProviderInfo#dc27582 flags:# supports_base_currencies:flags.0?true supports_limits:flags.1?true supports_quote:flags.2?true id:string name:string crypto_currencies:Vector<string> = Famufulum;

onrampAvailability#f9c84973 flags:# allowed:flags.0?true buy_allowed:flags.1?true country_code:string state:flags.2?string methods:Vector<Livenolo> = Simirepi;

onrampLimits#7be2677e base_currency:string base_min_amount:string base_max_amount:string crypto_min_amount:string crypto_max_amount:string payment_method:string = Kevapab;

onrampQuote#7a8011e9 base_currency:string base_amount:string crypto_currency:string crypto_amount:string crypto_price:string fee_amount:string extra_fee_amount:string network_fee_amount:string total_amount:string payment_method:string expires_date:int = Risuzoket;

onrampSession#d1e42e24 provider:string session_id:string url:string expires_date:int = Bokipani;

walletStateEmpty#9cb9b2ec flags:# creating:flags.0?true = Gifakuf;
walletState#95c5346b flags:# backup_enabled:flags.0?true can_export_phrase:flags.1?true can_enable_backup:flags.2?true address:string public_key:bytes balance:long = Gifakuf;

walletUserAddress#fe78eecc flags:# user_id:flags.0?long address:string public_key:bytes = Pitake;

wallet.userAddresses#928e7b55 addresses:Vector<Pitake> users:Vector<Peranupu> = wallet.Tikobuden;

walletTransactionPeerUser#d4ea706d flags:# user_id:long address:string domain:flags.0?string = Sozemevo;
walletTransactionPeerAddress#62cc1bc flags:# address:string domain:flags.0?string = Sozemevo;
walletTransactionPeerOnramp#e595186e flags:# address:string domain:flags.0?string provider_name:string = Sozemevo;
walletTransactionPeerUnsupported#728bed5a = Sozemevo;
walletTransactionPeerChannel#54e70c31 flags:# channel_id:long address:string domain:flags.0?string = Sozemevo;
walletTransactionPeerTelegramGift#f4729499 flags:# own_profile:flags.0?true = Sozemevo;

walletTransaction#952dc143 flags:# incoming:flags.0?true gasless:flags.1?true failed:flags.2?true key_change:flags.5?true comment_encrypted:flags.6?true id:string amount:long fee:long date:int peer:Sozemevo comment:flags.3?string tx_hash:flags.4?string nft:flags.7?wallet.Farevodol = Furirora;

wallet.transactions#4322d5a5 flags:# balance:long transactions:Vector<Furirora> next_offset:flags.0?string chats:Vector<Muguzevi> users:Vector<Peranupu> = wallet.Losise;

wallet.secretPhraseParts#e6d0ef01 token:string dcs:Vector<int> = wallet.Togiguf;

wallet.encryptedSecretPhrasePart#18e82537 data:bytes = wallet.Darigizap;

wallet.holderDc#f9d612ef dc:int public_key:bytes = wallet.Velete;

wallet.proofChallenge#99e41707 payload:string expires:int domain:string = wallet.Davovokuz;

walletOwnershipProof#60bccb0d timestamp:int signature:bytes = Gureled;

inputWalletNew#63a440dc = Dugetapud;
inputWalletImported#66a66a3b flags:# public_key:bytes anchor_public_key:flags.0?bytes proof:Gureled = Dugetapud;

tonConnectManifest#12229264 flags:# url:string name:string icon:flags.0?Makukiz = Sibabizi;

tonConnectSession#126556c6 flags:# pending:flags.0?true closing:flags.1?true closed:flags.2?true id:long dapp_client_id:string client_id:flags.3?string nonce:bytes manifest:flags.4?Sibabizi manifest_error:flags.5?int date:int = Tudigen;

wallet.tonConnectChallenge#4bc89693 challenge:bytes event_id:long = wallet.Manemu;

tonConnectNextEventId#582464e3 event_id:long = Mozelul;

tonConnectRequest#a15f8513 flags:# session_id:long msg_id:int body:bytes expires:int topic:flags.0?string trace_id:flags.1?string = Pipulodu;

wallet.tonConnectPending#85c0f124 session:Tudigen requests:Vector<Pipulodu> = wallet.Zikadan;

wallet.tonConnectSessions#e1f6896 sessions:Vector<Tudigen> = wallet.Lurabopup;

wallet.existingBalance#bde90a8d flags:# has_balance:flags.0?true url:string = wallet.Fasufelo;

wallet.nftAttribute#4c1ef10e trait_type:string value:string = wallet.Vimepuzaf;

wallet.nftItem#173dfaf3 flags:# collection_address:flags.0?string address:string owner_address:string index:string name:flags.1?string description:flags.2?string image:flags.3?Makukiz image_small:flags.4?Makukiz content_url:flags.5?Makukiz lottie:flags.6?Makukiz attributes:flags.7?Vector<wallet.Vimepuzaf> extra:flags.8?Kafagu gift:flags.9?Nenatuti = wallet.Farevodol;

wallet.nftItems#794d486f flags:# items:Vector<wallet.Farevodol> next_offset:flags.0?string = wallet.Zibefuv;

auth.firebasePnvIntent#df5ac00c nonce:string digital_credential_payload:string = auth.Digovisuz;

inputTonConnectOauthSession#629f66ce session_id:long challenge_answer:bytes body:bytes proof:Gureled = Vefodopok;

exportedNoPaidMessagesToken#695dd042 flags:# token:string url:string expires:flags.0?int = Dikilofid;

shareThemeDefault#95ace84f = Zetaposu;
shareThemeEmojiBackdrop#64b334e1 flags:# backdrop_id:flags.0?int emojis:flags.1?Vector<Zobegalo> = Zetaposu;
shareThemeGift#ebece66d stargift:Nenatuti = Zetaposu;
inputShareThemeGift#3fb92b5b stargift:Ributed = Zetaposu;

shareThemeBackdropOption#45c1d652 backdrop_id:int name:string center_color:int edge_color:int pattern_color:int text_color:int = Gavumivor;

shareThemeBackdropsNotModified#7a3f6dff = Tagufob;
shareThemeBackdrops#aaeadce0 hash:int backdrops:Vector<Gavumivor> = Tagufob;

inputWalletCardSticker#57df45a7 coordinates:Resoginen nft_address:string = Gimilada;

wallet.cardSticker#f3010cba coordinates:Resoginen nft:wallet.Farevodol = wallet.Bufopa;

wallet.card#8ed043b1 flags:# stickers:flags.0?Vector<wallet.Bufopa> bg_nft_item:flags.1?wallet.Farevodol address:string balance:long = wallet.Tuvazo;

payments.starGiftDepositPayload#725bb4eb nft_address:string payload:bytes amount:long = payments.Nedilip;

userWallet#454d2737 flags:# address:string balance:long public_key:flags.0?bytes state_init:flags.0?bytes = Kezobe;

widgetQueryTypeData#16d8cf0b flags:# with_wallet:flags.0?true = Kinusapar;
widgetQueryTypeSignData#192047dc wallet:Kezobe sign_data:Kafagu = Kinusapar;
widgetQueryTypeSentTransaction#ff3b33b4 wallet:Kezobe msg_hash:string = Kinusapar;

messages.botWidgetQueryAnswer#95b73023 flags:# result:flags.0?string = messages.Tukudip;

messages.widgetPublicDataNotModified#b9196e57 period:int = messages.Fomavuso;
messages.widgetPublicData#4493bff hash:long data:string period:int = messages.Fomavuso;

---functions---

invokeAfterMsg#cb9f372d {X:Type} msg_id:long query:!X = X;
invokeAfterMsgs#3dc4b4f0 {X:Type} msg_ids:Vector<long> query:!X = X;
initConnection#c1cd5ea9 {X:Type} flags:# api_id:int device_model:string system_version:string app_version:string system_lang_code:string lang_pack:string lang_code:string proxy:flags.0?Pumezal params:flags.1?Subaloloz query:!X = X;
invokeWithLayer#da9b0d0d {X:Type} layer:int query:!X = X;
invokeWithoutUpdates#bf9459b7 {X:Type} query:!X = X;
invokeWithMessagesRange#365275f2 {X:Type} range:Rotapu query:!X = X;
invokeWithTakeout#aca9fd2e {X:Type} takeout_id:long query:!X = X;
invokeWithBusinessConnection#dd289f8e {X:Type} connection_id:string query:!X = X;
invokeWithGooglePlayIntegrity#1df92984 {X:Type} nonce:string token:string query:!X = X;
invokeWithApnsSecret#0dae54f8 {X:Type} nonce:string secret:string query:!X = X;
invokeWithReCaptcha#adbb0f94 {X:Type} token:string query:!X = X;

auth.sendCode#a677244f phone_number:string api_id:int api_hash:string settings:Vidubate = auth.Megazake;
auth.signUp#aac7b717 flags:# no_joined_notifications:flags.0?true phone_number:string phone_code_hash:string first_name:string last_name:string = auth.Fumonurir;
auth.signIn#8d52a951 flags:# phone_number:string phone_code_hash:string phone_code:flags.0?string email_verification:flags.1?Fegobufa = auth.Fumonurir;
auth.logOut#3e72ba19 = auth.Zoruru;
auth.resetAuthorizations#9fab0d1a = Bool;
auth.exportAuthorization#e5bfffcd dc_id:int = auth.Sevezo;
auth.importAuthorization#a57a7dad id:long bytes:bytes = auth.Fumonurir;
auth.bindTempAuthKey#cdd42a05 perm_auth_key_id:long nonce:long expires_at:int encrypted_message:bytes = Bool;
auth.importBotAuthorization#67a3ff2c flags:int api_id:int api_hash:string bot_auth_token:string = auth.Fumonurir;
auth.checkPassword#d18b4d16 password:Vorezam = auth.Fumonurir;
auth.requestPasswordRecovery#d897bc66 = auth.Dokeduve;
auth.recoverPassword#37096c70 flags:# code:string new_settings:flags.0?account.Nirokis = auth.Fumonurir;
auth.resendCode#cae47523 flags:# phone_number:string phone_code_hash:string reason:flags.0?string = auth.Megazake;
auth.cancelCode#1f040578 phone_number:string phone_code_hash:string = Bool;
auth.dropTempAuthKeys#8e48a188 except_auth_keys:Vector<long> = Bool;
auth.exportLoginToken#b7e085fe api_id:int api_hash:string except_ids:Vector<long> = auth.Pefezi;
auth.importLoginToken#95ac5ce4 token:bytes = auth.Pefezi;
auth.acceptLoginToken#e894ad4d token:bytes = Semifine;
auth.checkRecoveryPassword#d36bf79 code:string = Bool;
auth.importWebTokenAuthorization#2db873a9 api_id:int api_hash:string web_auth_token:string = auth.Fumonurir;
auth.requestFirebaseSms#8e39261e flags:# phone_number:string phone_code_hash:string safety_net_token:flags.0?string play_integrity_token:flags.2?string ios_push_secret:flags.1?string = Bool;
auth.resetLoginEmail#7e960193 phone_number:string phone_code_hash:string = auth.Megazake;
auth.reportMissingCode#cb9deff6 phone_number:string phone_code_hash:string mnc:string = Bool;
auth.checkPaidAuth#56e59f9c phone_number:string phone_code_hash:string form_id:long = auth.Megazake;
auth.initPasskeyLogin#518ad0b7 api_id:int api_hash:string = auth.Disamofo;
auth.finishPasskeyLogin#9857ad07 flags:# credential:Sefunogus from_dc_id:flags.0?int from_auth_key_id:flags.0?long = auth.Fumonurir;
auth.cancelWebTokenAuthorization#490dada1 web_auth_token:string = Bool;
auth.initFirebasePnvLogin#644f15c0 flags:# except_ids:flags.0?Vector<long> api_id:int api_hash:string = auth.Digovisuz;
auth.finishFirebasePnvLogin#2c85094c google_token:string = auth.Fumonurir;
auth.firebasePnvSignUp#783f6b56 flags:# no_joined_notifications:flags.0?true first_name:string last_name:string = auth.Fumonurir;

account.registerDevice#ec86017a flags:# no_muted:flags.0?true token_type:int token:string app_sandbox:Bool secret:bytes other_uids:Vector<long> = Bool;
account.unregisterDevice#6a0d3206 token_type:int token:string other_uids:Vector<long> = Bool;
account.updateNotifySettings#84be5b93 peer:Varilez settings:Niluruluv = Bool;
account.getNotifySettings#12b3ad31 peer:Varilez = Zigefovob;
account.resetNotifySettings#db7e1747 = Bool;
account.updateProfile#78515775 flags:# first_name:flags.0?string last_name:flags.1?string about:flags.2?string = Peranupu;
account.updateStatus#6628562c offline:Bool = Bool;
account.getWallPapers#7967d36 hash:long = account.Ponogus;
account.reportPeer#c5ba3d86 peer:Gobodo reason:Zumomasut message:string = Bool;
account.checkUsername#2714d86c username:string = Bool;
account.updateUsername#3e0bdd7c username:string = Peranupu;
account.getPrivacy#dadbc950 key:Kekupof = account.Lebudal;
account.setPrivacy#c9f81ce8 key:Kekupof rules:Vector<Bufepebir> = account.Lebudal;
account.deleteAccount#a2c0cf74 flags:# reason:string password:flags.0?Vorezam = Bool;
account.getAccountTTL#8fc711d = Tivapelur;
account.setAccountTTL#2442485e ttl:Tivapelur = Bool;
account.sendChangePhoneCode#82574ae5 phone_number:string settings:Vidubate = auth.Megazake;
account.changePhone#70c32edb phone_number:string phone_code_hash:string phone_code:string = Peranupu;
account.updateDeviceLocked#38df3532 period:int = Bool;
account.getAuthorizations#e320c158 = account.Zuzisel;
account.resetAuthorization#df77f3bc hash:long = Bool;
account.getPassword#548a30f5 = account.Porefuva;
account.getPasswordSettings#9cd4eaf9 password:Vorezam = account.Favekesu;
account.updatePasswordSettings#a59b102f password:Vorezam new_settings:account.Nirokis = Bool;
account.sendConfirmPhoneCode#1b3faa88 hash:string settings:Vidubate = auth.Megazake;
account.confirmPhone#5f2178c3 phone_code_hash:string phone_code:string = Bool;
account.getTmpPassword#449e0b51 password:Vorezam period:int = account.Difireza;
account.getWebAuthorizations#182e6d6f = account.Loparena;
account.resetWebAuthorization#2d01b9ef hash:long = Bool;
account.resetWebAuthorizations#682d2594 = Bool;
account.getAllSecureValues#b288bc7d = Vector<Bumasade>;
account.getSecureValue#73665bc2 types:Vector<Vizisem> = Vector<Bumasade>;
account.saveSecureValue#899fe31d value:Numipuriv secure_secret_id:long = Bumasade;
account.deleteSecureValue#b880bc4b types:Vector<Vizisem> = Bool;
account.getAuthorizationForm#a929597a bot_id:long scope:string public_key:string = account.Relozovo;
account.acceptAuthorization#f3ed4c73 bot_id:long scope:string public_key:string value_hashes:Vector<Pebapa> credentials:Zirove = Bool;
account.sendVerifyPhoneCode#a5a356f9 phone_number:string settings:Vidubate = auth.Megazake;
account.verifyPhone#4dd3a7f6 phone_number:string phone_code_hash:string phone_code:string = Bool;
account.sendVerifyEmailCode#98e037bb purpose:Razagobu email:string = account.Sopefu;
account.verifyEmail#32da4cf purpose:Razagobu verification:Fegobufa = account.Nimakekam;
account.initTakeoutSession#8ef3eab0 flags:# contacts:flags.0?true message_users:flags.1?true message_chats:flags.2?true message_megagroups:flags.3?true message_channels:flags.4?true files:flags.5?true file_max_size:flags.5?long = account.Salafu;
account.finishTakeoutSession#1d2652ee flags:# success:flags.0?true = Bool;
account.confirmPasswordEmail#8fdf1920 code:string = Bool;
account.resendPasswordEmail#7a7f2a15 = Bool;
account.cancelPasswordEmail#c1cbd5b6 = Bool;
account.getContactSignUpNotification#9f07c728 = Bool;
account.setContactSignUpNotification#cff43f61 silent:Bool = Bool;
account.getNotifyExceptions#53577479 flags:# compare_sound:flags.1?true compare_stories:flags.2?true peer:flags.0?Varilez = Satiri;
account.getWallPaper#fc8ddbea wallpaper:Bepina = Gesudevu;
account.uploadWallPaper#e39a8f03 flags:# for_chat:flags.0?true file:Kelopupi mime_type:string settings:Sevezosi = Gesudevu;
account.saveWallPaper#6c5a5b37 wallpaper:Bepina unsave:Bool settings:Sevezosi = Bool;
account.installWallPaper#feed5769 wallpaper:Bepina settings:Sevezosi = Bool;
account.resetWallPapers#bb3b9804 = Bool;
account.getAutoDownloadSettings#56da0b3f = account.Pezonam;
account.saveAutoDownloadSettings#76f36233 flags:# low:flags.0?true high:flags.1?true settings:Dazipuna = Bool;
account.uploadTheme#1c3db333 flags:# file:Kelopupi thumb:flags.0?Kelopupi file_name:string mime_type:string = Lasumiro;
account.createTheme#652e4400 flags:# slug:string title:string document:flags.2?Zimutar settings:flags.3?Vector<Bepizifi> = Pupibam;
account.updateTheme#2bf40ccc flags:# format:string theme:Vodafumop slug:flags.0?string title:flags.1?string document:flags.2?Zimutar settings:flags.3?Vector<Bepizifi> = Pupibam;
account.saveTheme#f257106c theme:Vodafumop unsave:Bool = Bool;
account.installTheme#c727bb3b flags:# dark:flags.0?true theme:flags.1?Vodafumop format:flags.2?string base_theme:flags.3?Vupipekid = Bool;
account.getTheme#3a5869ec format:string theme:Vodafumop = Pupibam;
account.getThemes#7206e458 format:string hash:long = account.Pafumu;
account.setContentSettings#b574b16b flags:# sensitive_enabled:flags.0?true = Bool;
account.getContentSettings#8b9b4dae = account.Babeze;
account.getMultiWallPapers#65ad71dc wallpapers:Vector<Bepina> = Vector<Gesudevu>;
account.getGlobalPrivacySettings#eb2b4cf6 = Ramivar;
account.setGlobalPrivacySettings#1edaaac2 settings:Ramivar = Ramivar;
account.reportProfilePhoto#fa8cc6f5 peer:Gobodo photo_id:Sosusosid reason:Zumomasut message:string = Bool;
account.resetPassword#9308ce1b = account.Dinigunep;
account.declinePasswordReset#4c9409f6 = Bool;
account.getChatThemes#d638de89 hash:long = account.Pafumu;
account.setAuthorizationTTL#bf899aa0 authorization_ttl_days:int = Bool;
account.changeAuthorizationSettings#40f48462 flags:# confirmed:flags.3?true hash:long encrypted_requests_disabled:flags.0?Bool call_requests_disabled:flags.1?Bool = Bool;
account.getSavedRingtones#e1902288 hash:long = account.Sonegelo;
account.saveRingtone#3dea5b03 id:Zimutar unsave:Bool = account.Sezulode;
account.uploadRingtone#831a83a2 file:Kelopupi file_name:string mime_type:string = Lasumiro;
account.updateEmojiStatus#fbd3de6b emoji_status:Pivutop = Bool;
account.getDefaultEmojiStatuses#d6753386 hash:long = account.Gezezuvor;
account.getRecentEmojiStatuses#f578105 hash:long = account.Gezezuvor;
account.clearRecentEmojiStatuses#18201aae = Bool;
account.reorderUsernames#ef500eab order:Vector<string> = Bool;
account.toggleUsername#58d6b376 username:string active:Bool = Bool;
account.getDefaultProfilePhotoEmojis#e2750328 hash:long = Muroveb;
account.getDefaultGroupPhotoEmojis#915860ae hash:long = Muroveb;
account.getAutoSaveSettings#adcbbcda = account.Polikosob;
account.saveAutoSaveSettings#d69b8361 flags:# users:flags.0?true chats:flags.1?true broadcasts:flags.2?true peer:flags.3?Gobodo settings:Nusuzise = Bool;
account.deleteAutoSaveExceptions#53bc0020 = Bool;
account.invalidateSignInCodes#ca8ae8ba codes:Vector<string> = Bool;
account.updateColor#684d214e flags:# for_profile:flags.1?true color:flags.2?Rurariguf = Bool;
account.getDefaultBackgroundEmojis#a60ab9ce hash:long = Muroveb;
account.getChannelDefaultEmojiStatuses#7727a7d5 hash:long = account.Gezezuvor;
account.getChannelRestrictedStatusEmojis#35a9e0d5 hash:long = Muroveb;
account.updateBusinessWorkHours#4b00e066 flags:# business_work_hours:flags.0?Rifozirap = Bool;
account.updateBusinessLocation#9e6b131a flags:# geo_point:flags.1?Rosizi address:flags.0?string = Bool;
account.updateBusinessGreetingMessage#66cdafc4 flags:# message:flags.0?Pupesu = Bool;
account.updateBusinessAwayMessage#a26a7fa5 flags:# message:flags.0?Sagidedo = Bool;
account.updateConnectedBot#66a08c7e flags:# deleted:flags.1?true rights:flags.0?Pevezib bot:Memumope recipients:Ginagigom = Satiri;
account.getConnectedBots#4ea4c80f = account.Sogaber;
account.getBotBusinessConnection#76a86270 connection_id:string = Satiri;
account.updateBusinessIntro#a614d034 flags:# intro:flags.0?Tedokaf = Bool;
account.toggleConnectedBotPaused#646e1097 peer:Gobodo paused:Bool = Bool;
account.disablePeerConnectedBot#5e437ed9 peer:Gobodo = Bool;
account.updateBirthday#cc6e0c11 flags:# birthday:flags.0?Firelug = Bool;
account.createBusinessChatLink#8851e68e link:Butago = Pavubile;
account.editBusinessChatLink#8c3410af slug:string link:Butago = Pavubile;
account.deleteBusinessChatLink#60073674 slug:string = Bool;
account.getBusinessChatLinks#6f70dde1 = account.Lafovet;
account.resolveBusinessChatLink#5492e5ee slug:string = account.Bikerugo;
account.updatePersonalChannel#d94305e0 channel:Makonavif = Bool;
account.toggleSponsoredMessages#b9d9a38d enabled:Bool = Bool;
account.getReactionsNotifySettings#6dd654c = Badofaz;
account.setReactionsNotifySettings#316ce548 settings:Badofaz = Badofaz;
account.getCollectibleEmojiStatuses#2e7b4543 hash:long = account.Gezezuvor;
account.getPaidMessagesRevenue#19ba4a67 flags:# parent_peer:flags.0?Gobodo user_id:Memumope = account.Tifozoram;
account.toggleNoPaidMessagesException#fe2eda76 flags:# refund_charged:flags.0?true require_payment:flags.2?true parent_peer:flags.1?Gobodo user_id:Memumope = Bool;
account.setMainProfileTab#5dee78b0 tab:Rakakori = Bool;
account.saveMusic#b26732a9 flags:# unsave:flags.0?true id:Zimutar after_id:flags.1?Zimutar = Bool;
account.getSavedMusicIds#e09d5faf hash:long = account.Losusuto;
account.getUniqueGiftChatThemes#e42ce9c9 offset:string limit:int hash:long = account.Firobuvor;
account.initPasskeyRegistration#429547e8 = account.Girame;
account.registerPasskey#55b41fd6 credential:Sefunogus = Kogubu;
account.getPasskeys#ea1f0c52 = account.Videmur;
account.deletePasskey#f5b5563f id:string = Bool;
account.confirmBotConnection#67ed1f68 bot_id:Memumope = Bool;
account.getWebBrowserSettings#56655768 hash:long = account.Rufevez;
account.updateWebBrowserSettings#9adf82fe flags:# open_external_browser:flags.0?true display_close_button:flags.1?true = account.Rufevez;
account.toggleWebBrowserSettingsException#60ed4229 flags:# delete:flags.1?true open_external_browser:flags.0?Bool url:string = Satiri;
account.deleteWebBrowserSettingsExceptions#86a0765d = account.Rufevez;

users.getUsers#d91a548 id:Vector<Memumope> = Vector<Peranupu>;
users.getFullUser#b60f5918 id:Memumope = users.Gonanidur;
users.setSecureValueErrors#90c894b5 id:Memumope errors:Vector<Vigokatez> = Bool;
users.getRequirementsToContact#d89a83a3 id:Vector<Memumope> = Vector<Gimitasal>;
users.getSavedMusic#788d7fe3 id:Memumope offset:int limit:int hash:long = users.Damopogit;
users.getSavedMusicByID#7573a4e9 id:Memumope documents:Vector<Zimutar> = users.Damopogit;
users.suggestBirthday#fc533372 id:Memumope birthday:Firelug = Satiri;

contacts.getContactIDs#7adc669d hash:long = Vector<int>;
contacts.getStatuses#c4a353ee = Vector<Niduteb>;
contacts.getContacts#5dd69e12 hash:long = contacts.Pilifosuk;
contacts.importContacts#2c800be5 contacts:Vector<Namokaneb> = contacts.Vibebit;
contacts.deleteContacts#96a0e00 id:Vector<Memumope> = Satiri;
contacts.deleteByPhones#1013fd9e phones:Vector<string> = Bool;
contacts.block#2e2e8734 flags:# my_stories_from:flags.0?true id:Gobodo = Bool;
contacts.unblock#b550d328 flags:# my_stories_from:flags.0?true id:Gobodo = Bool;
contacts.getBlocked#9a868f80 flags:# my_stories_from:flags.0?true offset:int limit:int = contacts.Benofome;
contacts.search#5f58d0f flags:# broadcasts:flags.0?true bots:flags.1?true q:string limit:int = contacts.Vugefami;
contacts.resolveUsername#725afbbc flags:# username:string referer:flags.0?string = contacts.Magimike;
contacts.getTopPeers#973478b6 flags:# correspondents:flags.0?true bots_pm:flags.1?true bots_inline:flags.2?true phone_calls:flags.3?true forward_users:flags.4?true forward_chats:flags.5?true groups:flags.10?true channels:flags.15?true bots_app:flags.16?true bots_guestchat:flags.17?true offset:int limit:int hash:long = contacts.Kurirogu;
contacts.resetTopPeerRating#1ae373ac category:Gugofulu peer:Gobodo = Bool;
contacts.resetSaved#879537f1 = Bool;
contacts.getSaved#82f1e39f = Vector<Damesuva>;
contacts.toggleTopPeers#8514bdda enabled:Bool = Bool;
contacts.addContact#d9ba2e54 flags:# add_phone_privacy_exception:flags.0?true id:Memumope first_name:string last_name:string phone:string note:flags.1?Norebap = Satiri;
contacts.acceptContact#f831a20f id:Memumope = Satiri;
contacts.getLocated#d348bc44 flags:# background:flags.1?true geo_point:Rosizi self_expires:flags.0?int = Satiri;
contacts.blockFromReplies#29a8962c flags:# delete_message:flags.0?true delete_history:flags.1?true report_spam:flags.2?true msg_id:int = Satiri;
contacts.resolvePhone#8af94344 phone:string = contacts.Magimike;
contacts.exportContactToken#f8654027 = Lekozona;
contacts.importContactToken#13005788 token:string = Peranupu;
contacts.editCloseFriends#ba6705f0 id:Vector<long> = Bool;
contacts.setBlocked#94c65c76 flags:# my_stories_from:flags.0?true id:Vector<Gobodo> limit:int = Bool;
contacts.getBirthdays#daeda864 = contacts.Pisobapot;
contacts.getSponsoredPeers#b6c8c393 q:string = contacts.Nuneregi;
contacts.updateContactNote#139f63fb id:Memumope note:Norebap = Bool;
contacts.exportNoPaidMessagesToken#83c586ae flags:# revoke:flags.0?true temporary:flags.1?true = Dikilofid;
contacts.importNoPaidMessagesToken#35a7c6ca user_id:Memumope token:string = Peranupu;

messages.getMessages#63c66506 id:Vector<Pemazo> = messages.Ludofade;
messages.getDialogs#a0f4cb4f flags:# exclude_pinned:flags.0?true folder_id:flags.1?int offset_date:int offset_id:int offset_peer:Gobodo limit:int hash:long = messages.Tigigigu;
messages.getHistory#4423e6c5 peer:Gobodo offset_id:int offset_date:int add_offset:int limit:int max_id:int min_id:int hash:long = messages.Ludofade;
messages.search#29ee847a flags:# peer:Gobodo q:string from_id:flags.0?Gobodo saved_peer_id:flags.2?Gobodo saved_reaction:flags.3?Vector<Zobegalo> top_msg_id:flags.1?int filter:Tibamokof min_date:int max_date:int offset_id:int add_offset:int limit:int max_id:int min_id:int hash:long = messages.Ludofade;
messages.readHistory#e306d3a peer:Gobodo max_id:int = messages.Robunuzik;
messages.deleteHistory#b08f922a flags:# just_clear:flags.0?true revoke:flags.1?true peer:Gobodo max_id:int min_date:flags.2?int max_date:flags.3?int = messages.Fokila;
messages.deleteMessages#e58e95d2 flags:# revoke:flags.0?true id:Vector<int> = messages.Robunuzik;
messages.receivedMessages#5a954c0 max_id:int = Vector<Lipezag>;
messages.setTyping#58943ee2 flags:# peer:Gobodo top_msg_id:flags.0?int action:Mebegi = Bool;
messages.sendMessage#fef48f62 flags:# no_webpage:flags.1?true silent:flags.5?true background:flags.6?true clear_draft:flags.7?true noforwards:flags.14?true update_stickersets_order:flags.15?true invert_media:flags.16?true allow_paid_floodskip:flags.19?true peer:Gobodo reply_to:flags.0?Nafinorim message:string random_id:long reply_markup:flags.2?Dudipe entities:flags.3?Vector<Paruzofur> schedule_date:flags.10?int schedule_repeat_period:flags.24?int send_as:flags.13?Gobodo quick_reply_shortcut:flags.17?Buvedem effect:flags.18?long allow_paid_stars:flags.21?long suggested_post:flags.22?Rugamafu rich_message:flags.23?Tivavoba = Satiri;
messages.sendMedia#330e77f flags:# silent:flags.5?true background:flags.6?true clear_draft:flags.7?true noforwards:flags.14?true update_stickersets_order:flags.15?true invert_media:flags.16?true allow_paid_floodskip:flags.19?true peer:Gobodo reply_to:flags.0?Nafinorim media:Lumofufi message:string random_id:long reply_markup:flags.2?Dudipe entities:flags.3?Vector<Paruzofur> schedule_date:flags.10?int schedule_repeat_period:flags.24?int send_as:flags.13?Gobodo quick_reply_shortcut:flags.17?Buvedem effect:flags.18?long allow_paid_stars:flags.21?long suggested_post:flags.22?Rugamafu = Satiri;
messages.forwardMessages#13704a7c flags:# silent:flags.5?true background:flags.6?true with_my_score:flags.8?true drop_author:flags.11?true drop_media_captions:flags.12?true noforwards:flags.14?true allow_paid_floodskip:flags.19?true from_ephemeral:flags.25?true from_peer:Gobodo id:Vector<int> random_id:Vector<long> to_peer:Gobodo top_msg_id:flags.9?int reply_to:flags.22?Nafinorim schedule_date:flags.10?int schedule_repeat_period:flags.24?int send_as:flags.13?Gobodo quick_reply_shortcut:flags.17?Buvedem effect:flags.18?long video_timestamp:flags.20?int allow_paid_stars:flags.21?long suggested_post:flags.23?Rugamafu = Satiri;
messages.reportSpam#cf1592db peer:Gobodo = Bool;
messages.getPeerSettings#efd9a6a2 peer:Gobodo = messages.Sobirin;
messages.report#fc78af9b peer:Gobodo id:Vector<int> option:bytes message:string = Mivogor;
messages.getChats#49e9528f id:Vector<long> = messages.Keluzovub;
messages.getFullChat#aeb00b34 chat_id:long = messages.Bazovupo;
messages.editChatTitle#73783ffd chat_id:long title:string = Satiri;
messages.editChatPhoto#35ddd674 chat_id:long photo:Rivoti = Satiri;
messages.addChatUser#cbc6d107 chat_id:long user_id:Memumope fwd_limit:int = messages.Nodidelal;
messages.deleteChatUser#a2185cab flags:# revoke_history:flags.0?true chat_id:long user_id:Memumope = Satiri;
messages.createChat#92ceddd4 flags:# users:Vector<Memumope> title:string ttl_period:flags.0?int = messages.Nodidelal;
messages.getDhConfig#26cf8950 version:int random_length:int = messages.Dapegu;
messages.requestEncryption#f64daf43 user_id:Memumope random_id:int g_a:bytes = Lilinuvut;
messages.acceptEncryption#3dbc0415 peer:Susosem g_b:bytes key_fingerprint:long = Lilinuvut;
messages.discardEncryption#f393aea0 flags:# delete_history:flags.0?true chat_id:int = Bool;
messages.setEncryptedTyping#791451ed peer:Susosem typing:Bool = Bool;
messages.readEncryptedHistory#7f4b690a peer:Susosem max_date:int = Bool;
messages.sendEncrypted#44fa7a15 flags:# silent:flags.0?true peer:Susosem random_id:long data:bytes = messages.Marova;
messages.sendEncryptedFile#5559481d flags:# silent:flags.0?true peer:Susosem random_id:long data:bytes file:Vokenu = messages.Marova;
messages.sendEncryptedService#32d439a4 peer:Susosem random_id:long data:bytes = messages.Marova;
messages.receivedQueue#55a5bb66 max_qts:int = Vector<long>;
messages.reportEncryptedSpam#4b0c8c0f peer:Susosem = Bool;
messages.readMessageContents#36a73f77 id:Vector<int> = messages.Robunuzik;
messages.getStickers#d5a5d3a1 emoticon:string hash:long = messages.Nufamoz;
messages.getAllStickers#b8a0a1a8 hash:long = messages.Fonofetav;
messages.getWebPagePreview#570d6f6f flags:# message:string entities:flags.3?Vector<Paruzofur> = messages.Pofeso;
messages.exportChatInvite#a455de90 flags:# legacy_revoke_permanent:flags.2?true request_needed:flags.3?true peer:Gobodo expire_date:flags.0?int usage_limit:flags.1?int title:flags.4?string subscription_pricing:flags.5?Dimukuru = Duduli;
messages.checkChatInvite#3eadb1bb hash:string = Sivere;
messages.importChatInvite#de91436e hash:string = messages.Sibuze;
messages.getStickerSet#c8a0ec74 stickerset:Fifare hash:int = messages.Fosikibit;
messages.installStickerSet#c78fe460 stickerset:Fifare archived:Bool = messages.Magarun;
messages.uninstallStickerSet#f96e55de stickerset:Fifare = Bool;
messages.startBot#e6df7378 bot:Memumope peer:Gobodo random_id:long start_param:string = Satiri;
messages.getMessagesViews#5784d3e1 peer:Gobodo id:Vector<int> increment:Bool = messages.Rulezuk;
messages.editChatAdmin#a85bd1c2 chat_id:long user_id:Memumope is_admin:Bool = Bool;
messages.migrateChat#a2875319 chat_id:long = Satiri;
messages.searchGlobal#6126a43c flags:# broadcasts_only:flags.1?true groups_only:flags.2?true users_only:flags.3?true folder_id:flags.0?int community:flags.4?Makonavif q:string filter:Tibamokof min_date:int max_date:int offset_rate:int offset_peer:Gobodo offset_id:int limit:int = messages.Ludofade;
messages.reorderStickerSets#78337739 flags:# masks:flags.0?true emojis:flags.1?true order:Vector<long> = Bool;
messages.getDocumentByHash#b1f2061f sha256:bytes size:long mime_type:string = Lasumiro;
messages.getSavedGifs#5cf09635 hash:long = messages.Nifafiz;
messages.saveGif#327a30cb id:Zimutar unsave:Bool = Bool;
messages.getInlineBotResults#514e999d flags:# bot:Memumope peer:Gobodo geo_point:flags.0?Rosizi query:string offset:string = messages.Disabino;
messages.setInlineBotResults#bb12a419 flags:# gallery:flags.0?true private:flags.1?true query_id:long results:Vector<Kizorip> cache_time:int next_offset:flags.2?string switch_pm:flags.3?Durubit switch_webview:flags.4?Davisa = Bool;
messages.sendInlineBotResult#c0cf7646 flags:# silent:flags.5?true background:flags.6?true clear_draft:flags.7?true hide_via:flags.11?true peer:Gobodo reply_to:flags.0?Nafinorim random_id:long query_id:long id:string schedule_date:flags.10?int send_as:flags.13?Gobodo quick_reply_shortcut:flags.17?Buvedem allow_paid_stars:flags.21?long = Satiri;
messages.getMessageEditData#fda68d36 peer:Gobodo id:int = messages.Nedezub;
messages.editMessage#b106e66c flags:# no_webpage:flags.1?true invert_media:flags.16?true peer:Gobodo id:int message:flags.11?string media:flags.14?Lumofufi reply_markup:flags.2?Dudipe entities:flags.3?Vector<Paruzofur> schedule_date:flags.15?int schedule_repeat_period:flags.18?int quick_reply_shortcut_id:flags.17?int rich_message:flags.23?Tivavoba = Satiri;
messages.editInlineBotMessage#a423bb51 flags:# no_webpage:flags.1?true invert_media:flags.16?true id:Gumeris message:flags.11?string media:flags.14?Lumofufi reply_markup:flags.2?Dudipe entities:flags.3?Vector<Paruzofur> rich_message:flags.23?Tivavoba = Bool;
messages.getBotCallbackAnswer#9342ca07 flags:# game:flags.1?true peer:Gobodo msg_id:int data:flags.0?bytes password:flags.2?Vorezam = messages.Motireg;
messages.setBotCallbackAnswer#d58f130a flags:# alert:flags.1?true query_id:long message:flags.0?string url:flags.2?string cache_time:int = Bool;
messages.getPeerDialogs#e470bcfd peers:Vector<Tataduki> = messages.Mutuvipa;
messages.saveDraft#ad0fa15c flags:# no_webpage:flags.1?true invert_media:flags.6?true reply_to:flags.4?Nafinorim peer:Gobodo message:string entities:flags.3?Vector<Paruzofur> media:flags.5?Lumofufi effect:flags.7?long suggested_post:flags.8?Rugamafu rich_message:flags.9?Tivavoba = Bool;
messages.getAllDrafts#6a3f8d65 = Satiri;
messages.getFeaturedStickers#64780b14 hash:long = messages.Gemebusut;
messages.readFeaturedStickers#5b118126 id:Vector<long> = Bool;
messages.getRecentStickers#9da9403b flags:# attached:flags.0?true hash:long = messages.Disifut;
messages.saveRecentSticker#392718f8 flags:# attached:flags.0?true id:Zimutar unsave:Bool = Bool;
messages.clearRecentStickers#8999602d flags:# attached:flags.0?true = Bool;
messages.getArchivedStickers#57f17692 flags:# masks:flags.0?true emojis:flags.1?true offset_id:long limit:int = messages.Bilupe;
messages.getMaskStickers#640f82b8 hash:long = messages.Fonofetav;
messages.getAttachedStickers#cc5b67cc media:Gusumo = Vector<Mirorit>;
messages.setGameScore#8ef8ecc0 flags:# edit_message:flags.0?true force:flags.1?true peer:Gobodo id:int user_id:Memumope score:int = Satiri;
messages.setInlineGameScore#15ad9f64 flags:# edit_message:flags.0?true force:flags.1?true id:Gumeris user_id:Memumope score:int = Bool;
messages.getGameHighScores#e822649d peer:Gobodo id:int user_id:Memumope = messages.Rupuse;
messages.getInlineGameHighScores#f635e1b id:Gumeris user_id:Memumope = messages.Rupuse;
messages.getCommonChats#e40ca104 user_id:Memumope max_id:long limit:int = messages.Keluzovub;
messages.getWebPage#8d9692a3 url:string hash:int = messages.Sosesuli;
messages.toggleDialogPin#a731e257 flags:# pinned:flags.0?true peer:Tataduki = Bool;
messages.reorderPinnedDialogs#3b1adf37 flags:# force:flags.0?true folder_id:int order:Vector<Tataduki> = Bool;
messages.getPinnedDialogs#d6b94df2 folder_id:int = messages.Mutuvipa;
messages.setBotShippingResults#e5f672fa flags:# query_id:long error:flags.0?string shipping_options:flags.1?Vector<Repadadus> = Bool;
messages.setBotPrecheckoutResults#9c2dd95 flags:# success:flags.1?true query_id:long error:flags.0?string = Bool;
messages.uploadMedia#14967978 flags:# business_connection_id:flags.0?string peer:Gobodo media:Lumofufi = Nugapebes;
messages.sendScreenshotNotification#a1405817 peer:Gobodo reply_to:Nafinorim random_id:long = Satiri;
messages.getFavedStickers#4f1aaa9 hash:long = messages.Vezoga;
messages.faveSticker#b9ffc55b id:Zimutar unfave:Bool = Bool;
messages.getUnreadMentions#f107e790 flags:# peer:Gobodo top_msg_id:flags.0?int offset_id:int add_offset:int limit:int max_id:int min_id:int = messages.Ludofade;
messages.readMentions#36e5bf4d flags:# peer:Gobodo top_msg_id:flags.0?int = messages.Fokila;
messages.getRecentLocations#702a40e0 peer:Gobodo limit:int hash:long = messages.Ludofade;
messages.sendMultiMedia#1bf89d74 flags:# silent:flags.5?true background:flags.6?true clear_draft:flags.7?true noforwards:flags.14?true update_stickersets_order:flags.15?true invert_media:flags.16?true allow_paid_floodskip:flags.19?true peer:Gobodo reply_to:flags.0?Nafinorim multi_media:Vector<Gufapon> schedule_date:flags.10?int send_as:flags.13?Gobodo quick_reply_shortcut:flags.17?Buvedem effect:flags.18?long allow_paid_stars:flags.21?long = Satiri;
messages.uploadEncryptedFile#5057c497 peer:Susosem file:Vokenu = Nilonuv;
messages.searchStickerSets#35705b8a flags:# exclude_featured:flags.0?true q:string hash:long = messages.Potava;
messages.getSplitRanges#1cff7e08 = Vector<Rotapu>;
messages.markDialogUnread#8c5006f8 flags:# unread:flags.0?true parent_peer:flags.1?Gobodo peer:Tataduki = Bool;
messages.getDialogUnreadMarks#21202222 flags:# parent_peer:flags.0?Gobodo = Vector<Bavisovub>;
messages.clearAllDrafts#7e58ee9c = Bool;
messages.updatePinnedMessage#d2aaf7ec flags:# silent:flags.0?true unpin:flags.1?true pm_oneside:flags.2?true peer:Gobodo id:int = Satiri;
messages.sendVote#10ea6184 peer:Gobodo msg_id:int options:Vector<bytes> = Satiri;
messages.getPollResults#eda3e33b peer:Gobodo msg_id:int poll_hash:long = Satiri;
messages.getOnlines#6e2be050 peer:Gobodo = Lisudi;
messages.editChatAbout#def60797 peer:Gobodo about:string = Bool;
messages.editChatDefaultBannedRights#a5866b41 peer:Gobodo banned_rights:Kenosemop = Satiri;
messages.getEmojiKeywords#35a0e062 lang_code:string = Tadoloda;
messages.getEmojiKeywordsDifference#1508b6af lang_code:string from_version:int = Tadoloda;
messages.getEmojiKeywordsLanguages#4e9963b2 lang_codes:Vector<string> = Vector<Gogama>;
messages.getEmojiURL#d5b10c26 lang_code:string = Suzevefez;
messages.getSearchCounters#1bbcf300 flags:# peer:Gobodo saved_peer_id:flags.2?Gobodo top_msg_id:flags.0?int filters:Vector<Tibamokof> = Vector<messages.Dafizep>;
messages.requestUrlAuth#894cc99c flags:# peer:flags.1?Gobodo msg_id:flags.1?int button_id:flags.1?int url:flags.2?string in_app_origin:flags.3?string = Didigili;
messages.acceptUrlAuth#18dd4e92 flags:# write_allowed:flags.0?true share_phone_number:flags.3?true peer:flags.1?Gobodo msg_id:flags.1?int button_id:flags.1?int url:flags.2?string match_code:flags.4?string tonconnect_session:flags.5?Vefodopok = Didigili;
messages.hidePeerSettingsBar#4facb138 peer:Gobodo = Bool;
messages.getScheduledHistory#f516760b peer:Gobodo hash:long = messages.Ludofade;
messages.getScheduledMessages#bdbb0464 peer:Gobodo id:Vector<int> = messages.Ludofade;
messages.sendScheduledMessages#bd38850a peer:Gobodo id:Vector<int> = Satiri;
messages.deleteScheduledMessages#59ae2b16 peer:Gobodo id:Vector<int> = Satiri;
messages.getPollVotes#b86e380e flags:# peer:Gobodo id:int option:flags.0?bytes offset:flags.1?string limit:int = messages.Duzedike;
messages.toggleStickerSets#b5052fea flags:# uninstall:flags.0?true archive:flags.1?true unarchive:flags.2?true stickersets:Vector<Fifare> = Bool;
messages.getDialogFilters#efd48c89 = messages.Tavakem;
messages.getSuggestedDialogFilters#a29cd42c = Vector<Debizolug>;
messages.updateDialogFilter#1ad4a04a flags:# id:int filter:flags.0?Vutesiv = Bool;
messages.updateDialogFiltersOrder#c563c1e4 order:Vector<int> = Bool;
messages.getOldFeaturedStickers#7ed094a1 offset:int limit:int hash:long = messages.Gemebusut;
messages.getReplies#22ddd30c peer:Gobodo msg_id:int offset_id:int offset_date:int add_offset:int limit:int max_id:int min_id:int hash:long = messages.Ludofade;
messages.getDiscussionMessage#446972fd peer:Gobodo msg_id:int = messages.Fubeboris;
messages.readDiscussion#f731a9f4 peer:Gobodo msg_id:int read_max_id:int = Bool;
messages.unpinAllMessages#62dd747 flags:# peer:Gobodo top_msg_id:flags.0?int saved_peer_id:flags.1?Gobodo = messages.Fokila;
messages.deleteChat#5bd0ee50 chat_id:long = Bool;
messages.deletePhoneCallHistory#f9cbe409 flags:# revoke:flags.0?true = messages.Vefepogo;
messages.checkHistoryImport#43fe19f3 import_head:string = messages.Kovabef;
messages.initHistoryImport#34090c3b peer:Gobodo file:Kelopupi media_count:int = messages.Tozevebu;
messages.uploadImportedMedia#2a862092 peer:Gobodo import_id:long file_name:string media:Lumofufi = Nugapebes;
messages.startHistoryImport#b43df344 peer:Gobodo import_id:long = Bool;
messages.getExportedChatInvites#a2b5a3f6 flags:# revoked:flags.3?true peer:Gobodo admin_id:Memumope offset_date:flags.2?int offset_link:flags.2?string limit:int = messages.Bumemon;
messages.getExportedChatInvite#73746f5c peer:Gobodo link:string = messages.Mitisote;
messages.editExportedChatInvite#bdca2f75 flags:# revoked:flags.2?true peer:Gobodo link:string expire_date:flags.0?int usage_limit:flags.1?int request_needed:flags.3?Bool title:flags.4?string = messages.Mitisote;
messages.deleteRevokedExportedChatInvites#56987bd5 peer:Gobodo admin_id:Memumope = Bool;
messages.deleteExportedChatInvite#d464a42b peer:Gobodo link:string = Bool;
messages.getAdminsWithInvites#3920e6ef peer:Gobodo = messages.Lemagul;
messages.getChatInviteImporters#df04dd4e flags:# requested:flags.0?true subscription_expired:flags.3?true peer:Gobodo link:flags.1?string q:flags.2?string offset_date:int offset_user:Memumope limit:int = messages.Pimigego;
messages.setHistoryTTL#b80e5fe4 peer:Gobodo period:int = Satiri;
messages.checkHistoryImportPeer#5dc60f03 peer:Gobodo = messages.Fefisenen;
messages.setChatTheme#81202c9 peer:Gobodo theme:Runilol = Satiri;
messages.getMessageReadParticipants#31c1c44f peer:Gobodo msg_id:int = Vector<Muvamaf>;
messages.getSearchResultsCalendar#6aa3f6bd flags:# peer:Gobodo saved_peer_id:flags.2?Gobodo filter:Tibamokof offset_id:int offset_date:int = messages.Dunorev;
messages.getSearchResultsPositions#9c7f2f10 flags:# peer:Gobodo saved_peer_id:flags.2?Gobodo filter:Tibamokof offset_id:int limit:int = messages.Zukoposu;
messages.hideChatJoinRequest#7fe7e815 flags:# approved:flags.0?true peer:Gobodo user_id:Memumope = Satiri;
messages.hideAllChatJoinRequests#e085f4ea flags:# approved:flags.0?true peer:Gobodo link:flags.1?string = Satiri;
messages.toggleNoForwards#b2081a35 flags:# peer:Gobodo enabled:Bool request_msg_id:flags.0?int = Satiri;
messages.saveDefaultSendAs#ccfddf96 peer:Gobodo send_as:Gobodo = Bool;
messages.sendReaction#d30d78d4 flags:# big:flags.1?true add_to_recent:flags.2?true peer:Gobodo msg_id:int reaction:flags.0?Vector<Zobegalo> = Satiri;
messages.getMessagesReactions#8bba90e6 peer:Gobodo id:Vector<int> = Satiri;
messages.getMessageReactionsList#461b3f48 flags:# peer:Gobodo id:int reaction:flags.0?Zobegalo offset:flags.1?string limit:int = messages.Dabagupo;
messages.setChatAvailableReactions#864b2581 flags:# peer:Gobodo available_reactions:Firelan reactions_limit:flags.0?int paid_enabled:flags.1?Bool = Satiri;
messages.getAvailableReactions#18dea0ac hash:int = messages.Gagizid;
messages.setDefaultReaction#4f47a016 reaction:Zobegalo = Bool;
messages.translateText#a5eec345 flags:# peer:flags.0?Gobodo id:flags.0?Vector<int> text:flags.1?Vector<Norebap> to_lang:string tone:flags.2?string = messages.Takezu;
messages.getUnreadReactions#bd7f90ac flags:# peer:Gobodo top_msg_id:flags.0?int saved_peer_id:flags.1?Gobodo offset_id:int add_offset:int limit:int max_id:int min_id:int = messages.Ludofade;
messages.readReactions#9ec44f93 flags:# peer:Gobodo top_msg_id:flags.0?int saved_peer_id:flags.1?Gobodo = messages.Fokila;
messages.searchSentMedia#107e31a0 q:string filter:Tibamokof limit:int = messages.Ludofade;
messages.getAttachMenuBots#16fcc2cb hash:long = Pobegob;
messages.getAttachMenuBot#77216192 bot:Memumope = Fidite;
messages.toggleBotInAttachMenu#69f59d69 flags:# write_allowed:flags.0?true bot:Memumope enabled:Bool = Bool;
messages.requestWebView#269dc2c1 flags:# from_bot_menu:flags.4?true silent:flags.5?true compact:flags.7?true fullscreen:flags.8?true peer:Gobodo bot:Memumope url:flags.1?string start_param:flags.3?string theme_params:flags.2?Kafagu platform:string reply_to:flags.0?Nafinorim send_as:flags.13?Gobodo = Pazeta;
messages.prolongWebView#b0d81a83 flags:# silent:flags.5?true peer:Gobodo bot:Memumope query_id:long reply_to:flags.0?Nafinorim send_as:flags.13?Gobodo = Bool;
messages.requestSimpleWebView#413a3e73 flags:# from_switch_webview:flags.1?true from_side_menu:flags.2?true compact:flags.7?true fullscreen:flags.8?true bot:Memumope url:flags.3?string start_param:flags.4?string theme_params:flags.0?Kafagu platform:string = Pazeta;
messages.sendWebViewResultMessage#a4314f5 bot_query_id:string result:Kizorip = Kaferodop;
messages.sendWebViewData#dc0242c8 bot:Memumope random_id:long button_text:string data:string = Satiri;
messages.transcribeAudio#269e9a49 peer:Gobodo msg_id:int = messages.Rivuvok;
messages.rateTranscribedAudio#7f1d072f peer:Gobodo msg_id:int transcription_id:long good:Bool = Bool;
messages.getCustomEmojiDocuments#d9ab0f54 document_id:Vector<long> = Vector<Lasumiro>;
messages.getEmojiStickers#fbfca18f hash:long = messages.Fonofetav;
messages.getFeaturedEmojiStickers#ecf6736 hash:long = messages.Gemebusut;
messages.reportReaction#3f64c076 peer:Gobodo id:int reaction_peer:Gobodo = Bool;
messages.getTopReactions#bb8125ba limit:int hash:long = messages.Dofasiv;
messages.getRecentReactions#39461db2 limit:int hash:long = messages.Dofasiv;
messages.clearRecentReactions#9dfeefb4 = Bool;
messages.getExtendedMedia#84f80814 peer:Gobodo id:Vector<int> = Satiri;
messages.setDefaultHistoryTTL#9eb51445 period:int = Bool;
messages.getDefaultHistoryTTL#658b7188 = Naletaf;
messages.sendBotRequestedPeer#6c5cf2a7 flags:# peer:Gobodo msg_id:flags.0?int webapp_req_id:flags.1?string button_id:int requested_peers:Vector<Gobodo> = Satiri;
messages.getEmojiGroups#7488ce5b hash:int = messages.Zanogonaf;
messages.getEmojiStatusGroups#2ecd56cd hash:int = messages.Zanogonaf;
messages.getEmojiProfilePhotoGroups#21a548f3 hash:int = messages.Zanogonaf;
messages.searchCustomEmoji#2c11c0d7 emoticon:string hash:long = Muroveb;
messages.togglePeerTranslations#e47cb579 flags:# disabled:flags.0?true peer:Gobodo = Bool;
messages.getBotApp#34fdc5c3 app:Faratun hash:long = messages.Miramabib;
messages.requestAppWebView#53618bce flags:# write_allowed:flags.0?true compact:flags.7?true fullscreen:flags.8?true peer:Gobodo app:Faratun start_param:flags.1?string theme_params:flags.2?Kafagu platform:string = Pazeta;
messages.setChatWallPaper#8ffacae1 flags:# for_both:flags.3?true revert:flags.4?true peer:Gobodo wallpaper:flags.0?Bepina settings:flags.2?Sevezosi id:flags.1?int = Satiri;
messages.searchEmojiStickerSets#92b4494c flags:# exclude_featured:flags.0?true q:string hash:long = messages.Potava;
messages.getSavedDialogs#1e91fc99 flags:# exclude_pinned:flags.0?true parent_peer:flags.1?Gobodo offset_date:int offset_id:int offset_peer:Gobodo limit:int hash:long = messages.Sizapirok;
messages.getSavedHistory#998ab009 flags:# parent_peer:flags.0?Gobodo peer:Gobodo offset_id:int offset_date:int add_offset:int limit:int max_id:int min_id:int hash:long = messages.Ludofade;
messages.deleteSavedHistory#4dc5085f flags:# parent_peer:flags.0?Gobodo peer:Gobodo max_id:int min_date:flags.2?int max_date:flags.3?int = messages.Fokila;
messages.getPinnedSavedDialogs#d63d94e0 = messages.Sizapirok;
messages.toggleSavedDialogPin#ac81bbde flags:# pinned:flags.0?true peer:Tataduki = Bool;
messages.reorderPinnedSavedDialogs#8b716587 flags:# force:flags.0?true order:Vector<Tataduki> = Bool;
messages.getSavedReactionTags#3637e05b flags:# peer:flags.0?Gobodo hash:long = messages.Subika;
messages.updateSavedReactionTag#60297dec flags:# reaction:Zobegalo title:flags.0?string = Bool;
messages.getDefaultTagReactions#bdf93428 hash:long = messages.Dofasiv;
messages.getOutboxReadDate#8c4bfe5d peer:Gobodo msg_id:int = Sarolobuz;
messages.getQuickReplies#d483f2a8 hash:long = messages.Lufimonin;
messages.reorderQuickReplies#60331907 order:Vector<int> = Bool;
messages.checkQuickReplyShortcut#f1d0fbd3 shortcut:string = Bool;
messages.editQuickReplyShortcut#5c003cef shortcut_id:int shortcut:string = Bool;
messages.deleteQuickReplyShortcut#3cc04740 shortcut_id:int = Bool;
messages.getQuickReplyMessages#94a495c3 flags:# shortcut_id:int id:flags.0?Vector<int> hash:long = messages.Ludofade;
messages.sendQuickReplyMessages#6c750de1 peer:Gobodo shortcut_id:int id:Vector<int> random_id:Vector<long> = Satiri;
messages.deleteQuickReplyMessages#e105e910 shortcut_id:int id:Vector<int> = Satiri;
messages.toggleDialogFilterTags#fd2dda49 enabled:Bool = Bool;
messages.getMyStickers#d0b5e1fc offset_id:long limit:int = messages.Senimum;
messages.getEmojiStickerGroups#1dd840f5 hash:int = messages.Zanogonaf;
messages.getAvailableEffects#dea20a39 hash:int = messages.Neduveb;
messages.editFactCheck#589ee75 peer:Gobodo msg_id:int text:Norebap = Satiri;
messages.deleteFactCheck#d1da940c peer:Gobodo msg_id:int = Satiri;
messages.getFactCheck#b9cdc5ee peer:Gobodo msg_id:Vector<int> = Vector<Pokokeref>;
messages.requestMainWebView#c9e01e7b flags:# compact:flags.7?true fullscreen:flags.8?true peer:Gobodo bot:Memumope start_param:flags.1?string theme_params:flags.0?Kafagu platform:string = Pazeta;
messages.sendPaidReaction#58bbcb50 flags:# peer:Gobodo msg_id:int count:int random_id:long private:flags.0?Bepodadi = Satiri;
messages.togglePaidReactionPrivacy#435885b5 peer:Gobodo msg_id:int private:Bepodadi = Bool;
messages.getPaidReactionPrivacy#472455aa = Satiri;
messages.viewSponsoredMessage#269e3643 random_id:bytes = Bool;
messages.clickSponsoredMessage#8235057e flags:# media:flags.0?true fullscreen:flags.1?true random_id:bytes = Bool;
messages.reportSponsoredMessage#12cbf0c4 random_id:bytes option:bytes = channels.Legefizi;
messages.getSponsoredMessages#3d6ce850 flags:# peer:Gobodo msg_id:flags.0?int = messages.Pukidavad;
messages.savePreparedInlineMessage#f21f7f2f flags:# result:Kizorip user_id:Memumope peer_types:flags.0?Vector<Nirovim> = messages.Kitudu;
messages.getPreparedInlineMessage#857ebdb8 bot:Memumope id:string = messages.Gizeda;
messages.searchStickers#29b1c66a flags:# emojis:flags.0?true q:string emoticon:string lang_code:Vector<string> offset:int limit:int hash:long = messages.Bevamav;
messages.reportMessagesDelivery#5a6d7395 flags:# push:flags.0?true peer:Gobodo id:Vector<int> = Bool;
messages.getSavedDialogsByID#6f6f9c96 flags:# parent_peer:flags.1?Gobodo ids:Vector<Gobodo> = messages.Sizapirok;
messages.readSavedHistory#ba4a3b5b parent_peer:Gobodo peer:Gobodo max_id:int = Bool;
messages.toggleTodoCompleted#d3e03124 peer:Gobodo msg_id:int completed:Vector<int> incompleted:Vector<int> = Satiri;
messages.appendTodoList#21a61057 peer:Gobodo msg_id:int list:Vector<Disigu> = Satiri;
messages.toggleSuggestedPostApproval#8107455c flags:# reject:flags.1?true peer:Gobodo msg_id:int schedule_date:flags.0?int reject_comment:flags.2?string = Satiri;
messages.getForumTopics#3ba47bff flags:# peer:Gobodo q:flags.0?string offset_date:int offset_id:int offset_topic:int limit:int = messages.Pugisot;
messages.getForumTopicsByID#af0a4a08 peer:Gobodo topics:Vector<int> = messages.Pugisot;
messages.editForumTopic#cecc1134 flags:# peer:Gobodo topic_id:int title:flags.0?string icon_emoji_id:flags.1?long closed:flags.2?Bool hidden:flags.3?Bool = Satiri;
messages.updatePinnedForumTopic#175df251 peer:Gobodo topic_id:int pinned:Bool = Satiri;
messages.reorderPinnedForumTopics#e7841f0 flags:# force:flags.0?true peer:Gobodo order:Vector<int> = Satiri;
messages.createForumTopic#2f98c3d5 flags:# title_missing:flags.4?true peer:Gobodo title:string icon_color:flags.0?int icon_emoji_id:flags.3?long random_id:long send_as:flags.2?Gobodo = Satiri;
messages.deleteTopicHistory#d2816f10 peer:Gobodo top_msg_id:int = messages.Fokila;
messages.getEmojiGameInfo#fb7e8ca7 = messages.Futufus;
messages.summarizeText#abbbd346 flags:# peer:Gobodo id:int to_lang:flags.0?string tone:flags.2?string = Norebap;
messages.editChatCreator#f743b857 peer:Gobodo user_id:Memumope password:Vorezam = Satiri;
messages.getFutureChatCreatorAfterLeave#3b7d0ea6 peer:Gobodo = Peranupu;
messages.editChatParticipantRank#a00f32b0 peer:Gobodo participant:Gobodo rank:string = Satiri;
messages.declineUrlAuth#35436bbc url:string = Bool;
messages.checkUrlAuthMatchCode#c9a47b0b url:string match_code:string = Bool;
messages.composeMessageWithAI#daecc589 flags:# proofread:flags.0?true emojify:flags.3?true text:Norebap translate_to_lang:flags.1?string tone:flags.2?Vorezu = messages.Fipopep;
messages.reportReadMetrics#4067c5e6 peer:Gobodo metrics:Vector<Gafemeluk> = Bool;
messages.reportMusicListen#ddbcd819 id:Zimutar listened_duration:int = Bool;
messages.addPollAnswer#19bc4b6d peer:Gobodo msg_id:int answer:Vepelid = Satiri;
messages.deletePollAnswer#ac8505a5 peer:Gobodo msg_id:int option:bytes = Satiri;
messages.getUnreadPollVotes#43286cf2 flags:# peer:Gobodo top_msg_id:flags.0?int offset_id:int add_offset:int limit:int max_id:int min_id:int = messages.Ludofade;
messages.readPollVotes#1720b4d8 flags:# peer:Gobodo top_msg_id:flags.0?int = messages.Fokila;
messages.setBotGuestChatResult#b8f106e3 query_id:long result:Kizorip = Gumeris;
messages.deleteParticipantReactions#a0b80cf8 peer:Gobodo participant:Gobodo = Bool;
messages.deleteParticipantReaction#e3b7f82c peer:Gobodo msg_id:int participant:Gobodo = Satiri;
messages.getPersonalChannelHistory#55fb0996 user_id:Memumope limit:int max_id:int min_id:int hash:long = messages.Ludofade;
messages.getRichMessage#501569cf peer:Gobodo id:int = messages.Ludofade;
messages.translateRichMessage#1a542004 flags:# peer:flags.0?Gobodo id:flags.0?Vector<int> text:flags.1?Vector<Tivavoba> to_lang:string tone:flags.2?string = messages.Pedulibav;
messages.composeRichMessageWithAI#8d7ae6af flags:# proofread:flags.0?true emojify:flags.3?true text:flags.4?Tivavoba translate_to_lang:flags.1?string tone:flags.2?Vorezu = messages.Rabefopo;
messages.requestChatJoinWebView#ba9ee679 flags:# query_id:long theme_params:flags.0?Kafagu platform:string = Pazeta;
messages.setShareTheme#698a9b1a peer:Gobodo theme:Zetaposu = Bool;
messages.getShareThemeBackdrops#f4599ef2 hash:int = Tagufob;
messages.getBotWidgetQueryAnswer#5c550579 peer:Gobodo msg_id:int query_type:Kinusapar data:bytes = messages.Tukudip;
messages.setBotWidgetQueryAnswer#f8cdec6a flags:# query_id:long result:flags.0?string = Bool;
messages.editMessageWidgetData#f624bc1e flags:# peer:Gobodo id:int public_data:flags.0?string chat_data:flags.1?string = Satiri;
messages.editInlineBotMessageWidgetData#6396ce2b flags:# id:Gumeris public_data:flags.0?string chat_data:flags.1?string = Bool;
messages.editWidgetData#eac343c0 flags:# widget_id:long public_data:string cache_time:flags.0?int = Bool;
messages.getWidgetPublicData#6fc53181 peer:Gobodo msg_id:int hash:long = messages.Fomavuso;
messages.transcribeAudioFile#72d2ef7 file:Kelopupi = messages.Rivuvok;
messages.getTranscriptionLangs#ba6cd9aa flags:# peer:flags.0?Gobodo = Vector<string>;

updates.getState#edd4882a = updates.Fozalud;
updates.getDifference#19c2f763 flags:# pts:int pts_limit:flags.1?int pts_total_limit:flags.0?int date:int qts:int qts_limit:flags.2?int = updates.Lumedizuv;
updates.getChannelDifference#3173d78 flags:# force:flags.0?true channel:Makonavif filter:Doremap pts:int limit:int = updates.Gadobuva;

photos.updateProfilePhoto#9e82039 flags:# fallback:flags.0?true bot:flags.1?Memumope id:Sosusosid = photos.Zemetu;
photos.uploadProfilePhoto#388a3b5 flags:# fallback:flags.3?true bot:flags.5?Memumope file:flags.0?Kelopupi video:flags.1?Kelopupi video_start_ts:flags.2?double video_emoji_markup:flags.4?Butuvap = photos.Zemetu;
photos.deletePhotos#87cf7f2f id:Vector<Sosusosid> = Vector<long>;
photos.getUserPhotos#91cd32a8 user_id:Memumope offset:int max_id:long limit:int = photos.Basafop;
photos.uploadContactProfilePhoto#e14c4a71 flags:# suggest:flags.3?true save:flags.4?true user_id:Memumope file:flags.0?Kelopupi video:flags.1?Kelopupi video_start_ts:flags.2?double video_emoji_markup:flags.5?Butuvap = photos.Zemetu;

upload.saveFilePart#b304a621 file_id:long file_part:int bytes:bytes = Bool;
upload.getFile#be5335be flags:# precise:flags.0?true cdn_supported:flags.1?true location:Dalozaf offset:long limit:int = upload.Vitumo;
upload.saveBigFilePart#de7b673d file_id:long file_part:int file_total_parts:int bytes:bytes = Bool;
upload.getWebFile#24e6818d location:Fevesek offset:int limit:int = upload.Sugurenak;
upload.getCdnFile#395f69da file_token:bytes offset:long limit:int = upload.Tifober;
upload.reuploadCdnFile#9b2754a8 file_token:bytes request_token:bytes = Vector<Daruger>;
upload.getCdnFileHashes#91dc3f31 file_token:bytes offset:long = Vector<Daruger>;
upload.getFileHashes#9156982a location:Dalozaf offset:long = Vector<Daruger>;

help.getConfig#c4f9186b = Revufubi;
help.getNearestDc#1fb33026 = Guvomopak;
help.getAppUpdate#522d5a7d source:string = help.Vapemolo;
help.getInviteText#4d392343 = help.Rokide;
help.getSupport#9cdf08cd = help.Kefitopa;
help.setBotUpdatesStatus#ec22cfcd pending_updates_count:int message:string = Bool;
help.getCdnConfig#52029342 = Tubebu;
help.getRecentMeUrls#3dc0f114 referer:string = help.Sefusabo;
help.getTermsOfServiceUpdate#2ca51fd1 = help.Pemevo;
help.acceptTermsOfService#ee72f79a id:Kafagu = Bool;
help.getDeepLinkInfo#3fedc75f path:string = help.Piveto;
help.getAppConfig#61e3f854 hash:int = help.Vesomadef;
help.saveAppLog#6f02f748 events:Vector<Rubudu> = Bool;
help.getPassportConfig#c661ad08 hash:int = help.Bokemev;
help.getSupportName#d360e72c = help.Raraki;
help.getUserInfo#38a08d3 user_id:Memumope = help.Benitemo;
help.editUserInfo#66b91b70 user_id:Memumope message:string entities:Vector<Paruzofur> = help.Benitemo;
help.getPromoData#c0977421 = help.Libopude;
help.hidePromoData#1e251c95 peer:Gobodo = Bool;
help.dismissSuggestion#f50dbaa1 peer:Gobodo suggestion:string = Bool;
help.getCountriesList#735787a8 lang_code:string hash:int = help.Zedumir;
help.getPremiumPromo#b81b93d4 = help.Timorufig;
help.getPeerColors#da80f42f hash:int = help.Demusuke;
help.getPeerProfileColors#abcfa9fd hash:int = help.Demusuke;
help.getTimezonesList#49b30240 hash:int = help.Dafadet;

channels.readHistory#cc104937 channel:Makonavif max_id:int = Bool;
channels.deleteMessages#84c1fd4e channel:Makonavif id:Vector<int> = messages.Robunuzik;
channels.reportSpam#f44a8315 channel:Makonavif participant:Gobodo id:Vector<int> = Bool;
channels.getMessages#ad8c9a23 channel:Makonavif id:Vector<Pemazo> = messages.Ludofade;
channels.getParticipants#77ced9d0 channel:Makonavif filter:Segibag offset:int limit:int hash:long = channels.Pevapamu;
channels.getParticipant#a0ab6cc6 channel:Makonavif participant:Gobodo = channels.Dufase;
channels.getChannels#a7f6bbb id:Vector<Makonavif> = messages.Keluzovub;
channels.getFullChannel#8736a09 channel:Makonavif = messages.Bazovupo;
channels.createChannel#91006707 flags:# broadcast:flags.0?true megagroup:flags.1?true for_import:flags.3?true forum:flags.5?true title:string about:string geo_point:flags.2?Rosizi address:flags.2?string ttl_period:flags.4?int = Satiri;
channels.editAdmin#9a98ad68 flags:# channel:Makonavif user_id:Memumope admin_rights:Pukerasof rank:flags.0?string = Satiri;
channels.editTitle#566decd0 channel:Makonavif title:string = Satiri;
channels.editPhoto#f12e57c9 channel:Makonavif photo:Rivoti = Satiri;
channels.checkUsername#10e6bd2c channel:Makonavif username:string = Bool;
channels.updateUsername#3514b3de channel:Makonavif username:string = Bool;
channels.joinChannel#7f6a1e22 channel:Makonavif = messages.Sibuze;
channels.leaveChannel#f836aa95 channel:Makonavif = Satiri;
channels.inviteToChannel#c9e33d54 channel:Makonavif users:Vector<Memumope> = messages.Nodidelal;
channels.deleteChannel#c0111fe3 channel:Makonavif = Satiri;
channels.exportMessageLink#e63fadeb flags:# grouped:flags.0?true thread:flags.1?true channel:Makonavif id:int = Zulini;
channels.toggleSignatures#418d549c flags:# signatures_enabled:flags.0?true profiles_enabled:flags.1?true channel:Makonavif = Satiri;
channels.getAdminedPublicChannels#f8b036af flags:# by_location:flags.0?true check_limit:flags.1?true for_personal:flags.2?true for_community_peer:flags.3?true = messages.Keluzovub;
channels.editBanned#96e6cd81 channel:Makonavif participant:Gobodo banned_rights:Kenosemop = Satiri;
channels.getAdminLog#33ddf480 flags:# channel:Makonavif q:string events_filter:flags.0?Tofadev admins:flags.1?Vector<Memumope> max_id:long min_id:long limit:int = channels.Tagupanem;
channels.setStickers#ea8ca4f9 channel:Makonavif stickerset:Fifare = Bool;
channels.readMessageContents#eab5dc38 channel:Makonavif id:Vector<int> = Bool;
channels.deleteHistory#9baa9647 flags:# for_everyone:flags.0?true channel:Makonavif max_id:int = Satiri;
channels.togglePreHistoryHidden#eabbb94c channel:Makonavif enabled:Bool = Satiri;
channels.getLeftChannels#8341ecc0 offset:int = messages.Keluzovub;
channels.getGroupsForDiscussion#f5dad378 = messages.Keluzovub;
channels.setDiscussionGroup#40582bb2 broadcast:Makonavif group:Makonavif = Bool;
channels.editLocation#58e63f6d channel:Makonavif geo_point:Rosizi address:string = Bool;
channels.toggleSlowMode#edd49ef0 channel:Makonavif seconds:int = Satiri;
channels.getInactiveChannels#11e831ee = messages.Sokopago;
channels.convertToGigagroup#b290c69 channel:Makonavif = Satiri;
channels.getSendAs#e785a43f flags:# for_paid_reactions:flags.0?true for_live_stories:flags.1?true peer:Gobodo = channels.Nilesivim;
channels.deleteParticipantHistory#367544db channel:Makonavif participant:Gobodo = messages.Fokila;
channels.toggleJoinToSend#e4cb9580 channel:Makonavif enabled:Bool = Satiri;
channels.toggleJoinRequest#ecc2618 flags:# apply_to_invites:flags.1?true channel:Makonavif enabled:Bool guard_bot:flags.0?Memumope = Satiri;
channels.reorderUsernames#b45ced1d channel:Makonavif order:Vector<string> = Bool;
channels.toggleUsername#50f24105 channel:Makonavif username:string active:Bool = Bool;
channels.deactivateAllUsernames#a245dd3 channel:Makonavif = Bool;
channels.toggleForum#a2952b54 channel:Makonavif enabled:Bool tabs:Bool sidebar:Bool = Satiri;
channels.toggleAntiSpam#68f3e4eb channel:Makonavif enabled:Bool = Satiri;
channels.reportAntiSpamFalsePositive#a850a693 channel:Makonavif msg_id:int = Bool;
channels.toggleParticipantsHidden#6a6e7854 channel:Makonavif enabled:Bool = Satiri;
channels.updateColor#d8aa3671 flags:# for_profile:flags.1?true channel:Makonavif color:flags.2?int background_emoji_id:flags.0?long = Satiri;
channels.toggleViewForumAsMessages#9738bb15 channel:Makonavif enabled:Bool = Satiri;
channels.getChannelRecommendations#25a71742 flags:# channel:flags.0?Makonavif = messages.Keluzovub;
channels.updateEmojiStatus#f0d3e6a8 channel:Makonavif emoji_status:Pivutop = Satiri;
channels.setBoostsToUnblockRestrictions#ad399cee channel:Makonavif boosts:int = Satiri;
channels.setEmojiStickers#3cd930b7 channel:Makonavif stickerset:Fifare = Bool;
channels.restrictSponsoredMessages#9ae91519 channel:Makonavif restricted:Bool = Satiri;
channels.searchPosts#f2c4f24d flags:# hashtag:flags.0?string query:flags.1?string offset_rate:int offset_peer:Gobodo offset_id:int limit:int allow_paid_stars:flags.2?long = messages.Ludofade;
channels.updatePaidMessagesPrice#4b12327b flags:# broadcast_messages_allowed:flags.0?true channel:Makonavif send_paid_messages_stars:long = Satiri;
channels.toggleAutotranslation#167fc0a1 channel:Makonavif enabled:Bool = Satiri;
channels.getMessageAuthor#ece2a0e6 channel:Makonavif id:int = Peranupu;
channels.checkSearchPostsFlood#22567115 flags:# query:flags.0?string = Zagazid;
channels.setMainProfileTab#3583fcb1 channel:Makonavif tab:Rakakori = Bool;

bots.sendCustomRequest#aa2769ed custom_method:string params:Kafagu = Kafagu;
bots.answerWebhookJSONQuery#e6213f4d query_id:long data:Kafagu = Bool;
bots.setBotCommands#517165a scope:Nokaledu lang_code:string commands:Vector<Tareta> = Bool;
bots.resetBotCommands#3d8de0f9 scope:Nokaledu lang_code:string = Bool;
bots.getBotCommands#e34c0dd6 scope:Nokaledu lang_code:string = Vector<Tareta>;
bots.setBotMenuButton#4504d54f user_id:Memumope button:Tikafodil = Bool;
bots.getBotMenuButton#9c60eb28 user_id:Memumope = Tikafodil;
bots.setBotBroadcastDefaultAdminRights#788464e1 admin_rights:Pukerasof = Bool;
bots.setBotGroupDefaultAdminRights#925ec9ea admin_rights:Pukerasof = Bool;
bots.setBotInfo#10cf3123 flags:# bot:flags.2?Memumope lang_code:string name:flags.3?string about:flags.0?string description:flags.1?string = Bool;
bots.getBotInfo#dcd914fd flags:# bot:flags.0?Memumope lang_code:string = bots.Bolasov;
bots.reorderUsernames#9709b1c2 bot:Memumope order:Vector<string> = Bool;
bots.toggleUsername#53ca973 bot:Memumope username:string active:Bool = Bool;
bots.canSendMessage#1359f4e6 bot:Memumope = Bool;
bots.allowSendMessage#f132e3ef bot:Memumope = Satiri;
bots.invokeWebViewCustomMethod#87fc5e7 bot:Memumope custom_method:string params:Kafagu = Kafagu;
bots.getPopularAppBots#c2510192 offset:string limit:int = bots.Dakegof;
bots.addPreviewMedia#17aeb75a bot:Memumope lang_code:string media:Lumofufi = Vodivuge;
bots.editPreviewMedia#8525606f bot:Memumope lang_code:string media:Lumofufi new_media:Lumofufi = Vodivuge;
bots.deletePreviewMedia#2d0135b3 bot:Memumope lang_code:string media:Vector<Lumofufi> = Bool;
bots.reorderPreviewMedias#b627f3aa bot:Memumope lang_code:string order:Vector<Lumofufi> = Bool;
bots.getPreviewInfo#423ab3ad bot:Memumope lang_code:string = bots.Vutozibad;
bots.getPreviewMedias#a2a5594d bot:Memumope = Vector<Vodivuge>;
bots.updateUserEmojiStatus#ed9f30c5 user_id:Memumope emoji_status:Pivutop = Bool;
bots.toggleUserEmojiStatusPermission#6de6392 bot:Memumope enabled:Bool = Bool;
bots.checkDownloadFileParams#50077589 bot:Memumope file_name:string url:string = Bool;
bots.getAdminedBots#b0711d83 = Vector<Peranupu>;
bots.updateStarRefProgram#778b5ab3 flags:# bot:Memumope commission_permille:int duration_months:flags.0?int = Disuram;
bots.setCustomVerification#f4946757 flags:# enabled:flags.1?true bot:flags.0?Memumope peer:Gobodo custom_description:flags.2?Norebap = Bool;
bots.getBotRecommendations#a1b70815 bot:Memumope = users.Tuzabib;
bots.checkUsername#e3ac4c61 flags:# additional:flags.0?true username:string = Bool;
bots.createBot#e5b17f2b flags:# via_deeplink:flags.0?true name:string username:string manager_id:Memumope = Peranupu;
bots.exportBotToken#bd0d99eb bot:Memumope revoke:Bool = bots.Litudu;
bots.requestWebViewButton#31a2a35e user_id:Memumope button:Vodimo = bots.Ralunev;
bots.getRequestedWebViewButton#bf25b7f3 bot:Memumope webapp_req_id:string = Vodimo;
bots.getAccessSettings#213853a3 bot:Memumope = bots.Tugegas;
bots.editAccessSettings#31813cd8 flags:# restricted:flags.0?true bot:Memumope add_users:flags.1?Vector<Memumope> = Bool;
bots.setJoinChatResults#e71a4810 query_id:long result:Konori = Bool;
bots.addUsername#3501c08a bot:Memumope username:string = Bool;
bots.removeUsername#c704147d bot:Memumope username:string = Bool;

payments.getPaymentForm#37148dbb flags:# invoice:Folemagi theme_params:flags.0?Kafagu = payments.Zilurif;
payments.getPaymentReceipt#2478d1cc peer:Gobodo msg_id:int = payments.Rapebimot;
payments.validateRequestedInfo#b6c8f12b flags:# save:flags.0?true invoice:Folemagi info:Ralinez = payments.Malekesi;
payments.sendPaymentForm#2d03522f flags:# form_id:long invoice:Folemagi requested_info_id:flags.0?string shipping_option_id:flags.1?string credentials:Dimamili tip_amount:flags.2?long = payments.Legamu;
payments.getSavedInfo#227d824b = payments.Sidovub;
payments.clearSavedInfo#d83d70c1 flags:# credentials:flags.0?true info:flags.1?true = Bool;
payments.getBankCardData#2e79d779 number:string = payments.Fezuganib;
payments.exportInvoice#f91b065 invoice_media:Lumofufi = payments.Zibelu;
payments.assignAppStoreTransaction#80ed747d receipt:bytes purpose:Lekuzo = Satiri;
payments.assignPlayMarketTransaction#dffd50d3 receipt:Kafagu purpose:Lekuzo = Satiri;
payments.getPremiumGiftCodeOptions#2757ba54 flags:# boost_peer:flags.0?Gobodo = Vector<Ratabasir>;
payments.checkGiftCode#8e51b4c1 slug:string = payments.Gutogen;
payments.applyGiftCode#f6e26854 slug:string = Satiri;
payments.getGiveawayInfo#f4239425 peer:Gobodo msg_id:int = payments.Lezuteb;
payments.launchPrepaidGiveaway#5ff58f20 peer:Gobodo giveaway_id:long purpose:Lekuzo = Satiri;
payments.getStarsTopupOptions#c00ec7d3 = Vector<Mevemut>;
payments.getStarsStatus#4ea9b3bf flags:# ton:flags.0?true peer:Gobodo = payments.Seduteku;
payments.getStarsTransactions#69da4557 flags:# inbound:flags.0?true outbound:flags.1?true ascending:flags.2?true ton:flags.4?true subscription_id:flags.3?string peer:Gobodo offset:string limit:int = payments.Seduteku;
payments.sendStarsForm#7998c914 form_id:long invoice:Folemagi = payments.Legamu;
payments.refundStarsCharge#25ae8f4a user_id:Memumope charge_id:string = Satiri;
payments.getStarsRevenueStats#d91ffad6 flags:# dark:flags.0?true ton:flags.1?true peer:Gobodo = payments.Sikupate;
payments.getStarsRevenueWithdrawalUrl#2433dc92 flags:# ton:flags.0?true peer:Gobodo amount:flags.1?long password:Vorezam = payments.Vapuge;
payments.getStarsRevenueAdsAccountUrl#d1d7efc5 peer:Gobodo = payments.Takodepet;
payments.getStarsTransactionsByID#2dca16b8 flags:# ton:flags.0?true peer:Gobodo id:Vector<Bekadi> = payments.Seduteku;
payments.getStarsGiftOptions#d3c96bc8 flags:# user_id:flags.0?Memumope = Vector<Lofali>;
payments.getStarsSubscriptions#32512c5 flags:# missing_balance:flags.0?true peer:Gobodo offset:string = payments.Seduteku;
payments.changeStarsSubscription#c7770878 flags:# peer:Gobodo subscription_id:string canceled:flags.0?Bool = Bool;
payments.fulfillStarsSubscription#cc5bebb3 peer:Gobodo subscription_id:string = Bool;
payments.getStarsGiveawayOptions#bd1efd3e = Vector<Tememam>;
payments.getStarGifts#c4563590 hash:int = payments.Degidu;
payments.saveStarGift#2a2a697c flags:# unsave:flags.0?true stargift:Ributed = Bool;
payments.convertStarGift#74bf076b stargift:Ributed = Bool;
payments.botCancelStarsSubscription#6dfa0622 flags:# restore:flags.0?true user_id:Memumope charge_id:string = Bool;
payments.getConnectedStarRefBots#5869a553 flags:# peer:Gobodo offset_date:flags.2?int offset_link:flags.2?string limit:int = payments.Fapuzo;
payments.getConnectedStarRefBot#b7d998f0 peer:Gobodo bot:Memumope = payments.Fapuzo;
payments.getSuggestedStarRefBots#d6b48f7 flags:# order_by_revenue:flags.0?true order_by_date:flags.1?true peer:Gobodo offset:string limit:int = payments.Pegata;
payments.connectStarRefBot#7ed5348a peer:Gobodo bot:Memumope = payments.Fapuzo;
payments.editConnectedStarRefBot#e4fca4a3 flags:# revoked:flags.0?true peer:Gobodo link:string = payments.Fapuzo;
payments.getStarGiftUpgradePreview#9c9abcb1 gift_id:long = payments.Garavaril;
payments.upgradeStarGift#aed6e4f5 flags:# keep_original_details:flags.0?true stargift:Ributed = Satiri;
payments.transferStarGift#7f18176a stargift:Ributed to_id:Gobodo = Satiri;
payments.getUniqueStarGift#a1974d72 slug:string = payments.Rivivosig;
payments.getSavedStarGifts#a319e569 flags:# exclude_unsaved:flags.0?true exclude_saved:flags.1?true exclude_unlimited:flags.2?true exclude_unique:flags.4?true sort_by_value:flags.5?true exclude_upgradable:flags.7?true exclude_unupgradable:flags.8?true peer_color_available:flags.9?true exclude_hosted:flags.10?true peer:Gobodo collection_id:flags.6?int offset:string limit:int = payments.Malobu;
payments.getSavedStarGift#b455a106 stargift:Vector<Ributed> = payments.Malobu;
payments.getStarGiftWithdrawalUrl#c8ca817b flags:# stargift:Ributed tmp_password:bytes = payments.Zofasid;
payments.toggleChatStarGiftNotifications#60eaefa1 flags:# enabled:flags.0?true peer:Gobodo = Bool;
payments.toggleStarGiftsPinnedToTop#1513e7b0 peer:Gobodo stargift:Vector<Ributed> = Bool;
payments.canPurchaseStore#4fdc5ea7 purpose:Lekuzo = Bool;
payments.getResaleStarGifts#7a5fa236 flags:# sort_by_price:flags.1?true sort_by_num:flags.2?true for_craft:flags.4?true stars_only:flags.5?true attributes_hash:flags.0?long gift_id:long attributes:flags.3?Vector<Sopege> offset:string limit:int = payments.Zagalo;
payments.updateStarGiftPrice#edbe6ccb stargift:Ributed resell_amount:Rorune = Satiri;
payments.createStarGiftCollection#1f4a0e87 peer:Gobodo title:string stargift:Vector<Ributed> = Gabobuk;
payments.updateStarGiftCollection#4fddbee7 flags:# peer:Gobodo collection_id:int title:flags.0?string delete_stargift:flags.1?Vector<Ributed> add_stargift:flags.2?Vector<Ributed> order:flags.3?Vector<Ributed> = Gabobuk;
payments.reorderStarGiftCollections#c32af4cc peer:Gobodo order:Vector<int> = Bool;
payments.deleteStarGiftCollection#ad5648e8 peer:Gobodo collection_id:int = Bool;
payments.getStarGiftCollections#981b91dd peer:Gobodo hash:long = payments.Bilofiliv;
payments.getUniqueStarGiftValueInfo#4365af6b slug:string = payments.Kodugi;
payments.checkCanSendGift#c0c4edc9 gift_id:long = payments.Tusotuvap;
payments.getStarGiftAuctionState#5c9ff4d6 auction:Fosimo version:int = payments.Fesigorum;
payments.getStarGiftAuctionAcquiredGifts#6ba2cbec gift_id:long = payments.Mitatol;
payments.getStarGiftActiveAuctions#a5d0514d hash:long = payments.Fupuki;
payments.resolveStarGiftOffer#e9ce781c flags:# decline:flags.0?true offer_msg_id:int = Satiri;
payments.sendStarGiftOffer#8fb86b41 flags:# peer:Gobodo slug:string price:Rorune duration:int random_id:long allow_paid_stars:flags.0?long = Satiri;
payments.getStarGiftUpgradeAttributes#6d038b58 gift_id:long = payments.Bukiro;
payments.getCraftStarGifts#fd05dd00 gift_id:long offset:string limit:int = payments.Malobu;
payments.craftStarGift#b0f9684f stargift:Vector<Ributed> = Satiri;
payments.getCurrencyRates#d35983e8 = payments.Fagitamop;
payments.getOnrampProviders#3f3e00dc flags:# crypto_currency:flags.0?string = Vector<Famufulum>;
payments.getOnrampBaseCurrencies#1c8bedf3 provider:string crypto_currency:string = Vector<string>;
payments.getOnrampAvailability#2ec29951 flags:# provider:string crypto_currency:string base_currency:flags.0?string = Simirepi;
payments.getOnrampLimits#80e851fd flags:# provider:string crypto_currency:string base_currency:string payment_method:flags.0?string = Kevapab;
payments.getOnrampQuote#e06645fa flags:# provider:string crypto_currency:string base_currency:string base_amount:flags.0?string crypto_amount:flags.1?string payment_method:flags.2?string = Risuzoket;
payments.createOnrampSession#a2197cf6 flags:# provider:string crypto_currency:string address:string payment_method:flags.0?string base_currency:flags.1?string base_amount:flags.2?string memo:flags.3?string theme:flags.4?string success_return_url:flags.5?string fail_return_url:flags.6?string crypto_amount:flags.7?string = Bokipani;
payments.withdrawStarGift#ec2030ae flags:# keep_on_profile:flags.0?true stargift:Ributed tmp_password:bytes = Bool;
payments.depositStarGift#c0a2ea9f flags:# hide_sender:flags.0?true peer:Gobodo slug:string = payments.Nedilip;
payments.displayStarGift#4aa5f0fe flags:# peer:flags.0?Gobodo slug:string = Bool;
payments.deleteStarGift#3cdaf8aa stargift:Ributed = Bool;

stickers.createStickerSet#9021ab67 flags:# masks:flags.0?true emojis:flags.5?true text_color:flags.6?true user_id:Memumope title:string short_name:string thumb:flags.2?Zimutar stickers:Vector<Poliriro> software:flags.3?string = messages.Fosikibit;
stickers.removeStickerFromSet#f7760f51 sticker:Zimutar = messages.Fosikibit;
stickers.changeStickerPosition#ffb6d4ca sticker:Zimutar position:int = messages.Fosikibit;
stickers.addStickerToSet#8653febe stickerset:Fifare sticker:Poliriro = messages.Fosikibit;
stickers.setStickerSetThumb#a76a5392 flags:# stickerset:Fifare thumb:flags.0?Zimutar thumb_document_id:flags.1?long = messages.Fosikibit;
stickers.checkShortName#284b3639 short_name:string = Bool;
stickers.suggestShortName#4dafc503 title:string = stickers.Napipubem;
stickers.changeSticker#f5537ebc flags:# sticker:Zimutar emoji:flags.0?string mask_coords:flags.1?Bidureti keywords:flags.2?string = messages.Fosikibit;
stickers.renameStickerSet#124b1c00 stickerset:Fifare title:string = messages.Fosikibit;
stickers.deleteStickerSet#87704394 stickerset:Fifare = Bool;
stickers.replaceSticker#4696459a sticker:Zimutar new_sticker:Poliriro = messages.Fosikibit;

phone.getCallConfig#55451fa9 = Kafagu;
phone.requestCall#42ff96ed flags:# video:flags.0?true user_id:Memumope random_id:int g_a_hash:bytes protocol:Bupenub = phone.Beramobag;
phone.acceptCall#3bd2b4a0 peer:Kalasabim g_b:bytes protocol:Bupenub = phone.Beramobag;
phone.confirmCall#2efe1722 peer:Kalasabim g_a:bytes key_fingerprint:long protocol:Bupenub = phone.Beramobag;
phone.receivedCall#17d54f61 peer:Kalasabim = Bool;
phone.discardCall#b2cbc1c0 flags:# video:flags.0?true peer:Kalasabim duration:int reason:Vezapad connection_id:long = Satiri;
phone.setCallRating#59ead627 flags:# user_initiative:flags.0?true peer:Kalasabim rating:int comment:string = Satiri;
phone.saveCallDebug#277add7e peer:Kalasabim debug:Kafagu = Bool;
phone.sendSignalingData#ff7a9383 peer:Kalasabim data:bytes = Bool;
phone.createGroupCall#48cdc6d8 flags:# rtmp_stream:flags.2?true peer:Gobodo random_id:int title:flags.0?string schedule_date:flags.1?int = Satiri;
phone.joinGroupCall#8fb53057 flags:# muted:flags.0?true video_stopped:flags.2?true call:Dazesi join_as:Gobodo invite_hash:flags.1?string public_key:flags.3?int256 block:flags.3?bytes params:Kafagu = Satiri;
phone.leaveGroupCall#500377f9 call:Dazesi source:int = Satiri;
phone.inviteToGroupCall#7b393160 call:Dazesi users:Vector<Memumope> = Satiri;
phone.discardGroupCall#7a777135 call:Dazesi = Satiri;
phone.toggleGroupCallSettings#974392f2 flags:# reset_invite_hash:flags.1?true call:Dazesi join_muted:flags.0?Bool messages_enabled:flags.2?Bool send_paid_messages_stars:flags.3?long = Satiri;
phone.getGroupCall#41845db call:Dazesi limit:int = phone.Zofizare;
phone.getGroupParticipants#c558d8ab call:Dazesi ids:Vector<Gobodo> sources:Vector<int> offset:string limit:int = phone.Felokami;
phone.checkGroupCall#b59cf977 call:Dazesi sources:Vector<int> = Vector<int>;
phone.toggleGroupCallRecord#f128c708 flags:# start:flags.0?true video:flags.2?true call:Dazesi title:flags.1?string video_portrait:flags.2?Bool = Satiri;
phone.editGroupCallParticipant#a5273abf flags:# call:Dazesi participant:Gobodo muted:flags.0?Bool volume:flags.1?int raise_hand:flags.2?Bool video_stopped:flags.3?Bool video_paused:flags.4?Bool presentation_paused:flags.5?Bool = Satiri;
phone.editGroupCallTitle#1ca6ac0a call:Dazesi title:string = Satiri;
phone.getGroupCallJoinAs#ef7c213a peer:Gobodo = phone.Getugi;
phone.exportGroupCallInvite#e6aa647f flags:# can_self_unmute:flags.0?true call:Dazesi = phone.Pimozotep;
phone.toggleGroupCallStartSubscription#219c34e6 call:Dazesi subscribed:Bool = Satiri;
phone.startScheduledGroupCall#5680e342 call:Dazesi = Satiri;
phone.saveDefaultGroupCallJoinAs#575e1f8c peer:Gobodo join_as:Gobodo = Bool;
phone.joinGroupCallPresentation#cbea6bc4 call:Dazesi params:Kafagu = Satiri;
phone.leaveGroupCallPresentation#1c50d144 call:Dazesi = Satiri;
phone.getGroupCallStreamChannels#1ab21940 call:Dazesi = phone.Velomev;
phone.getGroupCallStreamRtmpUrl#5af4c73a flags:# live_story:flags.0?true peer:Gobodo revoke:Bool = phone.Regeseval;
phone.saveCallLog#41248786 peer:Kalasabim file:Kelopupi = Bool;
phone.createConferenceCall#7d0444bb flags:# muted:flags.0?true video_stopped:flags.2?true join:flags.3?true random_id:int public_key:flags.3?int256 block:flags.3?bytes params:flags.3?Kafagu = Satiri;
phone.deleteConferenceCallParticipants#8ca60525 flags:# only_left:flags.0?true kick:flags.1?true call:Dazesi ids:Vector<long> block:bytes = Satiri;
phone.sendConferenceCallBroadcast#c6701900 call:Dazesi block:bytes = Satiri;
phone.inviteConferenceCallParticipant#bcf22685 flags:# video:flags.0?true call:Dazesi user_id:Memumope = Satiri;
phone.declineConferenceCallInvite#3c479971 msg_id:int = Satiri;
phone.getGroupCallChainBlocks#ee9f88a6 call:Dazesi sub_chain_id:int offset:int limit:int = Satiri;
phone.sendGroupCallMessage#b1d11410 flags:# call:Dazesi random_id:long message:Norebap allow_paid_stars:flags.0?long send_as:flags.1?Gobodo = Satiri;
phone.sendGroupCallEncryptedMessage#e5afa56d call:Dazesi encrypted_message:bytes = Bool;
phone.deleteGroupCallMessages#f64f54f7 flags:# report_spam:flags.0?true call:Dazesi messages:Vector<int> = Satiri;
phone.deleteGroupCallParticipantMessages#1dbfeca0 flags:# report_spam:flags.0?true call:Dazesi participant:Gobodo = Satiri;
phone.getGroupCallStars#6f636302 call:Dazesi = phone.Ragesep;
phone.saveDefaultSendAs#4167add1 call:Dazesi send_as:Gobodo = Bool;

langpack.getLangPack#f2f2330a lang_pack:string lang_code:string = Fumesevum;
langpack.getStrings#efea3803 lang_pack:string lang_code:string keys:Vector<string> = Vector<Lupoka>;
langpack.getDifference#cd984aa5 lang_pack:string lang_code:string from_version:int = Fumesevum;
langpack.getLanguages#42c6978f lang_pack:string = Vector<Piketep>;
langpack.getLanguage#6a596502 lang_pack:string lang_code:string = Piketep;

folders.editPeerFolders#6847d0ab folder_peers:Vector<Gipokelo> = Satiri;

stats.getBroadcastStats#ab42441a flags:# dark:flags.0?true channel:Makonavif = stats.Vunideze;
stats.loadAsyncGraph#621d5fa0 flags:# token:string x:flags.0?long = Sodege;
stats.getMegagroupStats#dcdf8607 flags:# dark:flags.0?true channel:Makonavif = stats.Korosib;
stats.getMessagePublicForwards#5f150144 channel:Makonavif msg_id:int offset:string limit:int = stats.Dusirepi;
stats.getMessageStats#b6e0a3f5 flags:# dark:flags.0?true channel:Makonavif msg_id:int = stats.Dobivotem;
stats.getStoryStats#374fef40 flags:# dark:flags.0?true peer:Gobodo id:int = stats.Relirag;
stats.getStoryPublicForwards#a6437ef6 peer:Gobodo id:int offset:string limit:int = stats.Dusirepi;
stats.getPollStats#c27dfa68 flags:# dark:flags.0?true peer:Gobodo msg_id:int = stats.Nupapidum;

chatlists.exportChatlistInvite#8472478e chatlist:Pamepufi title:string peers:Vector<Gobodo> = chatlists.Nakadod;
chatlists.deleteExportedInvite#719c5c5e chatlist:Pamepufi slug:string = Bool;
chatlists.editExportedInvite#653db63d flags:# chatlist:Pamepufi slug:string title:flags.1?string peers:flags.2?Vector<Gobodo> = Pafurudo;
chatlists.getExportedInvites#ce03da83 chatlist:Pamepufi = chatlists.Nufalab;
chatlists.checkChatlistInvite#41c10fff slug:string = chatlists.Gemumaril;
chatlists.joinChatlistInvite#a6b1e39a slug:string peers:Vector<Gobodo> = Satiri;
chatlists.getChatlistUpdates#89419521 chatlist:Pamepufi = chatlists.Zasibasu;
chatlists.joinChatlistUpdates#e089f8f5 chatlist:Pamepufi peers:Vector<Gobodo> = Satiri;
chatlists.hideChatlistUpdates#66e486fb chatlist:Pamepufi = Bool;
chatlists.getLeaveChatlistSuggestions#fdbcd714 chatlist:Pamepufi = Vector<Neritelik>;
chatlists.leaveChatlist#74fae13a chatlist:Pamepufi peers:Vector<Gobodo> = Satiri;

stories.canSendStory#30eb63f0 peer:Gobodo = stories.Velakunog;
stories.sendStory#8f9e6898 flags:# pinned:flags.2?true noforwards:flags.4?true fwd_modified:flags.7?true peer:Gobodo media:Lumofufi media_areas:flags.5?Vector<Nabutilul> caption:flags.0?string entities:flags.1?Vector<Paruzofur> privacy_rules:Vector<Bufepebir> random_id:long period:flags.3?int fwd_from_id:flags.6?Gobodo fwd_from_story:flags.6?int albums:flags.8?Vector<int> music:flags.9?Zimutar = Satiri;
stories.editStory#2c63a72b flags:# peer:Gobodo id:int media:flags.0?Lumofufi media_areas:flags.3?Vector<Nabutilul> caption:flags.1?string entities:flags.1?Vector<Paruzofur> privacy_rules:flags.2?Vector<Bufepebir> music:flags.4?Zimutar = Satiri;
stories.deleteStories#ae59db5f peer:Gobodo id:Vector<int> = Vector<int>;
stories.togglePinned#9a75a1ef peer:Gobodo id:Vector<int> pinned:Bool = Vector<int>;
stories.getAllStories#eeb0d625 flags:# next:flags.1?true hidden:flags.2?true state:flags.0?string = stories.Tefitus;
stories.getPinnedStories#5821a5dc peer:Gobodo offset_id:int limit:int = stories.Rodoki;
stories.getStoriesArchive#b4352016 peer:Gobodo offset_id:int limit:int = stories.Rodoki;
stories.getStoriesByID#5774ca74 peer:Gobodo id:Vector<int> = stories.Rodoki;
stories.toggleAllStoriesHidden#7c2557c4 hidden:Bool = Bool;
stories.readStories#a556dac8 peer:Gobodo max_id:int = Vector<int>;
stories.incrementStoryViews#b2028afb peer:Gobodo id:Vector<int> = Bool;
stories.getStoryViewsList#7ed23c57 flags:# just_contacts:flags.0?true reactions_first:flags.2?true forwards_first:flags.3?true peer:Gobodo q:flags.1?string id:int offset:string limit:int = stories.Vozoka;
stories.getStoriesViews#28e16cc8 peer:Gobodo id:Vector<int> = stories.Lenikuzos;
stories.exportStoryLink#7b8def20 peer:Gobodo id:int = Sabivel;
stories.report#19d8eb45 peer:Gobodo id:Vector<int> option:bytes message:string = Mivogor;
stories.activateStealthMode#57bbd166 flags:# past:flags.0?true future:flags.1?true = Satiri;
stories.sendReaction#7fd736b2 flags:# add_to_recent:flags.0?true peer:Gobodo story_id:int reaction:Zobegalo = Satiri;
stories.getPeerStories#2c4ada50 peer:Gobodo = stories.Bivigi;
stories.getAllReadPeerStories#9b5ae7f9 = Satiri;
stories.getPeerMaxIDs#78499170 id:Vector<Gobodo> = Vector<Kefado>;
stories.getChatsToSend#a56a8b60 = messages.Keluzovub;
stories.togglePeerStoriesHidden#bd0415c4 peer:Gobodo hidden:Bool = Bool;
stories.getStoryReactionsList#b9b2881f flags:# forwards_first:flags.2?true peer:Gobodo id:int reaction:flags.0?Zobegalo offset:flags.1?string limit:int = stories.Ginikono;
stories.togglePinnedToTop#b297e9b peer:Gobodo id:Vector<int> = Bool;
stories.searchPosts#d1810907 flags:# hashtag:flags.0?string area:flags.1?Nabutilul peer:flags.2?Gobodo offset:string limit:int = stories.Botugasil;
stories.createAlbum#a36396e5 peer:Gobodo title:string stories:Vector<int> = Porone;
stories.updateAlbum#5e5259b6 flags:# peer:Gobodo album_id:int title:flags.0?string delete_stories:flags.1?Vector<int> add_stories:flags.2?Vector<int> order:flags.3?Vector<int> = Porone;
stories.reorderAlbums#8535fbd9 peer:Gobodo order:Vector<int> = Bool;
stories.deleteAlbum#8d3456d0 peer:Gobodo album_id:int = Bool;
stories.getAlbums#25b3eac7 peer:Gobodo hash:long = stories.Basezakal;
stories.getAlbumStories#ac806d61 peer:Gobodo album_id:int offset:int limit:int = stories.Rodoki;
stories.startLive#d069ccde flags:# pinned:flags.2?true noforwards:flags.4?true rtmp_stream:flags.5?true peer:Gobodo caption:flags.0?string entities:flags.1?Vector<Paruzofur> privacy_rules:Vector<Bufepebir> random_id:long messages_enabled:flags.6?Bool send_paid_messages_stars:flags.7?long = Satiri;

premium.getBoostsList#60f67660 flags:# gifts:flags.0?true peer:Gobodo offset:string limit:int = premium.Ritagili;
premium.getMyBoosts#be77b4a = premium.Duvalodep;
premium.applyBoost#6b7da746 flags:# slots:flags.0?Vector<int> peer:Gobodo = premium.Duvalodep;
premium.getBoostsStatus#42f1f61 peer:Gobodo = premium.Kakolur;
premium.getUserBoosts#39854d1f peer:Gobodo user_id:Memumope = premium.Ritagili;

smsjobs.isEligibleToJoin#edc39d0 = smsjobs.Rifibogog;
smsjobs.join#a74ece2d = Bool;
smsjobs.leave#9898ad73 = Bool;
smsjobs.updateSettings#93fa0bf flags:# allow_international:flags.0?true = Bool;
smsjobs.getStatus#10a698e8 = smsjobs.Fadulirok;
smsjobs.getSmsJob#778d902f job_id:string = Dasazol;
smsjobs.finishJob#4f1ebf24 flags:# job_id:string error:flags.0?string = Bool;

fragment.getCollectibleInfo#be1e85ba collectible:Kimapamu = fragment.Novuruvof;

aicompose.createTone#4aa83913 flags:# display_author:flags.0?true emoji_id:long title:string prompt:string = Vumodo;
aicompose.updateTone#903bcf59 flags:# tone:Vorezu display_author:flags.0?Bool emoji_id:flags.1?long title:flags.2?string prompt:flags.3?string = Vumodo;
aicompose.saveTone#1782cbb1 tone:Vorezu unsave:Bool = Bool;
aicompose.deleteTone#dd39316a tone:Vorezu = Bool;
aicompose.getTone#b2e8ba03 tone:Vorezu = aicompose.Zanuvimol;
aicompose.getTones#abd59201 hash:long = aicompose.Zanuvimol;
aicompose.getToneExample#d1b4ab14 tone:Vorezu num:int = Varegod;

communities.create#a63859ec flags:# hidden:flags.1?true title:string about:flags.0?string peer:Gobodo = Satiri;
communities.togglePeerLink#736dcfea flags:# visible:flags.0?true hidden:flags.1?true deleted:flags.2?true community:Makonavif peer:Gobodo = Bool;
communities.getJoinedCommunities#a663e830 = messages.Keluzovub;
communities.toggleCommunityCollapsedInDialogs#d766e3ea flags:# collapsed:flags.0?true community:Makonavif = Satiri;
communities.getPeerLinkRequests#93773344 community:Makonavif offset:string limit:int = communities.Modupu;
communities.togglePeerLinkRequestApproval#8c8219a8 flags:# reject:flags.0?true community:Makonavif peer:Gobodo = Bool;
communities.toggleAllPeerLinkRequestApproval#bfe3dd3d flags:# reject:flags.0?true community:Makonavif = Bool;
communities.toggleParticipantBanned#9967ad0f flags:# unban:flags.0?true community:Makonavif participant:Gobodo = Bool;
communities.getParticipantJoinedChats#f87eabab community:Makonavif participant:Gobodo = communities.Dezabolan;

ephemeral.sendMessage#ba8d5f35 flags:# invert_media:flags.6?true welcome:flags.7?true anchor:flags.9?true noforwards:flags.10?true peer:flags.8?Gobodo receiver_id:Memumope query_id:flags.0?long message:string entities:flags.1?Vector<Paruzofur> media:flags.2?Lumofufi reply_markup:flags.3?Dudipe rich_message:flags.4?Tivavoba random_id:long reply_to:flags.5?Nafinorim = Satiri;
ephemeral.deleteMessage#92f6e797 flags:# peer:flags.0?Gobodo receiver_id:Memumope id:int = Bool;
ephemeral.reportMessage#8704f2bf peer:Gobodo id:int option:bytes message:string = Mivogor;
ephemeral.getCallbackAnswer#3fa464c8 flags:# peer:Gobodo id:int data:flags.1?bytes = messages.Motireg;
ephemeral.editMessage#cf9c725b flags:# invert_media:flags.5?true welcome:flags.6?true peer:flags.7?Gobodo receiver_id:Memumope id:int message:flags.0?string media:flags.3?Lumofufi entities:flags.1?Vector<Paruzofur> reply_markup:flags.2?Dudipe rich_message:flags.4?Tivavoba = Satiri;
ephemeral.deleteWelcomeMessage#e882a9e1 peer:Gobodo id:int = Bool;
ephemeral.deleteAllWelcomeMessages#734f9721 peer:Gobodo = Bool;
ephemeral.getWelcomeMessages#db9ac18d peer:Gobodo hash:long = ephemeral.Lirile;

toncenter.performApiRequest#8d7bdd61 flags:# post:flags.0?true endpoint:string query:flags.1?string payload:flags.2?string = toncenter.Zerubufak;
toncenter.getStreamingUrl#cdaf63c7 = toncenter.Tovubifu;

wallet.getState#ab83b33a = Gifakuf;
wallet.getUserAddresses#5275dfdd flags:# force:flags.0?true id:Vector<Memumope> addresses:Vector<string> = wallet.Tikobuden;
wallet.getTransactions#a8830a83 flags:# inbound:flags.0?true outbound:flags.1?true offset:string limit:int = wallet.Losise;
wallet.getTransactionsByIDs#811ceab6 id:Vector<string> = wallet.Losise;
wallet.getTransactionsByMsgHash#a6bb795d msg_hash:Vector<string> = wallet.Losise;
wallet.exportSecretPhrase#9077c9ac flags:# password:flags.0?Vorezam = wallet.Togiguf;
wallet.fetchEncryptedSecretPhrasePart#f53925cf token:string public_key:bytes = wallet.Darigizap;
wallet.replaceWallet#d8c72eec flags:# wallet:Dugetapud password:flags.0?Vorezam = Gifakuf;
wallet.disableBackup#b0bf0da flags:# password:flags.0?Vorezam new_public_key:flags.1?bytes proof:flags.2?Gureled = Gifakuf;
wallet.getBackupHolderDcs#d179d494 = Vector<wallet.Velete>;
wallet.enableBackup#4500c525 flags:# parts:Vector<bytes> new_public_key:flags.1?bytes proof:flags.2?Gureled = Gifakuf;
wallet.getProofChallenge#2025e697 = wallet.Davovokuz;
wallet.sendTransfer#d9e5d9e2 flags:# data_normal:bytes data_gasless:flags.0?bytes user_id:Memumope random_id:long = Satiri;
wallet.getGaslessInfo#742df0a1 = Satiri;
wallet.getExistingWaltBalance#691f4360 = wallet.Fasufelo;
wallet.getNfts#8c12f3a4 offset:string limit:int = wallet.Zibefuv;
wallet.tonConnectCreateSession#cc931046 dapp_client_id:string manifest_url:string = Tudigen;
wallet.tonConnectRegisterKey#338bcf1c session_id:long client_id:string = wallet.Manemu;
wallet.tonConnectSubmitConnectResult#c2c00779 flags:# error:flags.0?true session_id:long challenge_answer:bytes body:bytes trace_id:flags.1?string = Bool;
wallet.tonConnectGetPending#11aee065 flags:# dapp_client_id:flags.0?string session_id:flags.1?long = wallet.Zikadan;
wallet.tonConnectClaimRequest#66b57b41 flags:# declined:flags.1?true session_id:long msg_id:int app_request_id:string challenge_answer:flags.0?bytes = Bool;
wallet.tonConnectSubmitResponse#fac67d3c flags:# session_id:long msg_id:int body:bytes trace_id:flags.0?string = Bool;
wallet.tonConnectNextEventId#775d7244 session_id:long = Mozelul;
wallet.tonConnectCloseSession#d63f61ce flags:# session_id:long body:flags.0?bytes = Bool;
wallet.tonConnectGetSessions#a7ffb56e = wallet.Lurabopup;
wallet.setCardStickers#68509ac flags:# stickers:Vector<Gimilada> bg_nft_address:flags.0?string = wallet.Tuvazo;
