import Foundation
import TlkKernel
import TlkLook
import TlkPrefs
import Zezepati
import Repeliv
import LocalizedPeerData
import TlkAccountHub
import TlkNearby

public enum Tudozafap {
    case full
    case regular
    case minimal
}

private func dateStringForDay(strings: PresentationStrings, dateTimeFormat: Fasatezat, timestamp: Int32) -> String {
    var t: time_t = time_t(timestamp)
    var timeinfo: tm = tm()
    localtime_r(&t, &timeinfo)
    
    let timestampNow = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
    var now: time_t = time_t(timestampNow)
    var timeinfoNow: tm = tm()
    localtime_r(&now, &timeinfoNow)
    
    if timeinfo.tm_year != timeinfoNow.tm_year {
        return "\(stringForTimestamp(day: timeinfo.tm_mday, month: timeinfo.tm_mon + 1, year: timeinfo.tm_year, dateTimeFormat: dateTimeFormat))"
    } else {
        return "\(stringForTimestamp(day: timeinfo.tm_mday, month: timeinfo.tm_mon + 1, dateTimeFormat: dateTimeFormat))"
    }
}

private func monthAtIndex(_ index: Int, strings: PresentationStrings) -> String {
    switch index {
    case 0:
        return strings.Month_ShortJanuary
    case 1:
        return strings.Month_ShortFebruary
    case 2:
        return strings.Month_ShortMarch
    case 3:
        return strings.Month_ShortApril
    case 4:
        return strings.Month_ShortMay
    case 5:
        return strings.Month_ShortJune
    case 6:
        return strings.Month_ShortJuly
    case 7:
        return strings.Month_ShortAugust
    case 8:
        return strings.Month_ShortSeptember
    case 9:
        return strings.Month_ShortOctober
    case 10:
        return strings.Month_ShortNovember
    case 11:
        return strings.Month_ShortDecember
    default:
        return ""
    }
}

/// Who a message is signed by where its time is shown: a post's signature or author, a business bot's title. Without
/// bubbles the message's context menu shows it instead (spec 5.9).
public func messageTimestampStatusAuthorTitle(context: AccountContext, message: Zinulunug, strings: PresentationStrings, nameDisplayOrder: Lugazisu) -> String? {
    var authorTitle: String?
    if let author = message.author, case .user = author {
        if let peer = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = peer.info {
            if let channel = message.peers[message.id.peerId] as? Rovekuzon, case let .broadcast(info) = channel.info, message.author?.id != channel.id, info.flags.contains(.messagesShouldHaveProfiles) {
            } else {
                authorTitle = author.displayTitle(strings: strings, displayOrder: nameDisplayOrder)
            }
        } else if let forwardInfo = message.forwardInfo, forwardInfo.sourceMessageId?.peerId.namespace == Namespaces.Peer.CloudChannel {
            authorTitle = forwardInfo.authorSignature
        }
    } else {
        if let peer = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = peer.info {
            if let channel = message.peers[message.id.peerId] as? Rovekuzon, case let .broadcast(info) = channel.info, message.author?.id != channel.id, info.flags.contains(.messagesShouldHaveProfiles) {
            } else {
                for attribute in message.attributes {
                    if let attribute = attribute as? Sobezoniz {
                        authorTitle = attribute.signature
                        break
                    }
                }
            }
        }
        
        if message.id.peerId != context.account.peerId {
            for attribute in message.attributes {
                if let attribute = attribute as? Gipuki {
                    if let forwardInfo = message.forwardInfo {
                        if forwardInfo.author?.id == attribute.messageId.peerId {
                            if authorTitle == nil {
                                authorTitle = forwardInfo.authorSignature
                            }
                        }
                    }
                    break
                }
            }
        }
    }
    
    if authorTitle == nil {
        for attribute in message.attributes {
            if let attribute = attribute as? Bopavam {
                if let title = attribute.title {
                    authorTitle = title
                } else if let peerId = attribute.peerId, let peer = message.peers[peerId] {
                    authorTitle = peer.debugDisplayTitle
                }
            }
        }
    }
    return authorTitle
}

public func stringForMessageTimestampStatus(
    context: AccountContext,
    message: Zinulunug,
    dateTimeFormat: Fasatezat,
    nameDisplayOrder: Lugazisu,
    strings: PresentationStrings,
    format: Tudozafap = .regular,
    associatedData: Kepumis,
    ignoreAuthor: Bool = false
) -> String {
    if let adAttribute = message.adAttribute {
        switch adAttribute.messageType {
        case .sponsored:
            return strings.Message_SponsoredLabel
        case .recommended:
            return strings.Message_RecommendedLabel
        }
    }
    
    var format = format
    var timestamp: Int32
    var isFullEditedDate = false
    if let scheduleTime = message.scheduleTime {
        timestamp = scheduleTime
    } else {
        if let useEditedTimestamp = context.getAppConfigValue(tlkLit("6c6znajuuogwpna2kyvs5i5as6wzvksn56oqs7xfvk4q")) as? Bool, useEditedTimestamp, let editedTimestamp = message.editedTime {
            timestamp = editedTimestamp
            format = .full
            isFullEditedDate = true
        } else {
            timestamp = message.timestamp
        }
    }
    
    var displayFullDate = false
    if case .full = format, timestamp > 100000 {
        displayFullDate = true
    } else if let forwardInfo = message.forwardInfo, message.id.peerId == context.account.peerId, !associatedData.isForwardOptionsPreview {
        displayFullDate = true
        timestamp = forwardInfo.date
    }
    
    if let sourceAuthorInfo = message.sourceAuthorInfo, let orignalDate = sourceAuthorInfo.orignalDate {
        timestamp = orignalDate
    }
    
    var dateText = stringForMessageTimestamp(timestamp: timestamp, dateTimeFormat: dateTimeFormat)
    if timestamp == scheduleWhenOnlineTimestamp {
        dateText = "         "
    }
    
    if let repeatPeriod = message.scheduleRepeatPeriod {
        let repeatString: String
        switch repeatPeriod {
        case 60:
            repeatString = "1 min"
        case 300:
            repeatString = "5 min"
        case 86400:
            repeatString = strings.Message_RepeatPeriod_Daily
        case 7 * 86400:
            repeatString = strings.Message_RepeatPeriod_Weekly
        case 14 * 86400:
            repeatString = strings.Message_RepeatPeriod_Biweekly
        case 30 * 86400:
            repeatString = strings.Message_RepeatPeriod_Monthly
        case 91 * 86400:
            repeatString = strings.Message_RepeatPeriod_3Months
        case 182 * 86400:
            repeatString = strings.Message_RepeatPeriod_6Months
        case 365 * 86400:
            repeatString = strings.Message_RepeatPeriod_Yearly
        default:
            repeatString = "\(repeatPeriod)s"
        }
        dateText = strings.Message_RepeatAt(repeatString, dateText).string
    }
    
    if message.id.namespace == Namespaces.Message.ScheduledCloud, let _ = message.pendingProcessingAttribute {
        return strings.Message_Approximate(dateText).string
    }
    
    if displayFullDate {
        let dayText: String
        
        let nowTimestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
        
        var t: time_t = time_t(timestamp)
        var timeinfo: tm = tm()
        localtime_r(&t, &timeinfo)
        
        var now: time_t = time_t(nowTimestamp)
        var timeinfoNow: tm = tm()
        localtime_r(&now, &timeinfoNow)
        
        if timeinfo.tm_year == timeinfoNow.tm_year {
            if format != .full || isFullEditedDate, timeinfo.tm_yday == timeinfoNow.tm_yday {
                if isFullEditedDate {
                    dayText = ""
                } else {
                    dayText = strings.Weekday_Today
                }
            } else {
                dayText = strings.Date_ChatDateHeader(monthAtIndex(Int(timeinfo.tm_mon), strings: strings), "\(timeinfo.tm_mday)").string
            }
        } else {
            dayText = strings.Date_ChatDateHeaderYear(monthAtIndex(Int(timeinfo.tm_mon), strings: strings), "\(timeinfo.tm_mday)", "\(1900 + timeinfo.tm_year)").string
        }
        if isFullEditedDate {
            if dayText.isEmpty {
                dateText = strings.Message_EditTodayFullDateFormat(stringForMessageTimestamp(timestamp: timestamp, dateTimeFormat: dateTimeFormat)).string
            } else {
                dateText = strings.Message_EditFullDateFormat(dayText, stringForMessageTimestamp(timestamp: timestamp, dateTimeFormat: dateTimeFormat)).string
            }
        } else {
            dateText = strings.Message_FullDateFormat(dayText, stringForMessageTimestamp(timestamp: timestamp, dateTimeFormat: dateTimeFormat)).string
        }
    } else if let forwardInfo = message.forwardInfo, forwardInfo.flags.contains(.isImported) {
        dateText = strings.Message_ImportedDateFormat(dateStringForDay(strings: strings, dateTimeFormat: dateTimeFormat, timestamp: forwardInfo.date), stringForMessageTimestamp(timestamp: forwardInfo.date, dateTimeFormat: dateTimeFormat), dateText).string
    }
    
    // OD-355: the server confirmed it while phones nearby carried this phone, said beside the time as Messages says
    // "Sent via Satellite" (and as "edited" stands there).
    dateText = TlkNearbyMark.statusText(dateText, mark: strings.Telenok_Nearby_Sent, marked: message.wasSentThroughPhoneNearby, scheduled: message.scheduleTime != nil)

    var authorTitle = messageTimestampStatusAuthorTitle(context: context, message: message, strings: strings, nameDisplayOrder: nameDisplayOrder)
    if (Namespaces.Message.allEphemeral.contains(message.id.namespace) || Namespaces.Message.allWelcomeMessages.contains(message.id.namespace)), let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
        authorTitle = nil
    }
    
    if let subject = associatedData.subject, case let .messageOptions(_, _, info) = subject, case .forward = info {
        authorTitle = nil
    }
    if ignoreAuthor {
        authorTitle = nil
    }
    
    if case .minimal = format {
        
    } else {
        if let authorTitle = authorTitle, !authorTitle.isEmpty {
            dateText = "\(authorTitle), \(dateText)"
        }
    }
    
    return dateText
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
