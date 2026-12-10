import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Sasevo
import TlkRing

// The bridge from the call log row (Sanenen) to Telenok's call model (TlkRing), used while TlkRingSwitch
// is on. Everything here is internal to CallListUI: no base module's interface changes.

/// The call log's words from the app's strings.
struct TlkRingCallWords: TlkRingWording {
    let strings: PresentationStrings

    var missedShort: String {
        return self.strings.Notification_CallMissedShort
    }

    var outgoingShort: String {
        return self.strings.Notification_CallOutgoingShort
    }

    var incomingShort: String {
        return self.strings.Notification_CallIncomingShort
    }

    func spokenMissed(video: Bool) -> String {
        return video ? self.strings.Call_VoiceOver_VideoCallMissed : self.strings.Call_VoiceOver_VoiceCallMissed
    }

    func spokenOutgoing(video: Bool) -> String {
        return video ? self.strings.Call_VoiceOver_VideoCallOutgoing : self.strings.Call_VoiceOver_VoiceCallOutgoing
    }

    func spokenIncoming(video: Bool) -> String {
        return video ? self.strings.Call_VoiceOver_VideoCallIncoming : self.strings.Call_VoiceOver_VoiceCallIncoming
    }

    func seconds(_ value: Int32) -> String {
        return self.strings.Call_ShortSeconds(value)
    }

    func minutes(_ value: Int32) -> String {
        return self.strings.Call_ShortMinutes(value)
    }

    func withDuration(_ direction: String, _ duration: String) -> String {
        return self.strings.Notification_CallTimeFormat(direction, duration).string
    }
}

/// The texts and marks of one call log row.
struct TlkRingCallRowText {
    var title: NSAttributedString?
    var status: NSAttributedString?
    var spokenStatus: String = ""
    var hasOutgoing = false
    var isVideo = false
    /// More than one person: the row shows their avatars and names.
    var groupPeople: [Borusedu] = []
}

/// The log records of a row's messages: the first service action of each message, when it is a call.
func tlkRingCallRecords(messages: [Zinulunug]) -> (records: [TlkRingLogRecord], people: [Int64: Borusedu]) {
    var records: [TlkRingLogRecord] = []
    var people: [Int64: Borusedu] = [:]
    // The model knows people by number: each peer gets the next one, in order of first appearance.
    var numbers: [Borusedu.Id: Int64] = [:]
    func number(_ peer: Borusedu) -> Int64 {
        if let value = numbers[peer.id] {
            return value
        }
        let value = Int64(numbers.count)
        numbers[peer.id] = value
        people[value] = peer
        return value
    }
    for message in messages {
        guard let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu else {
            continue
        }
        let isIncoming = message.flags.contains(.Incoming)
        switch action.action {
        case let .phoneCall(_, discardReason, duration, isVideo):
            var missed = false
            if let discardReason, case .missed = discardReason {
                missed = true
            }
            records.append(TlkRingLogRecord(isIncoming: isIncoming, isVideo: isVideo, timestamp: message.timestamp, kind: .direct(missed: missed, duration: duration)))
        case let .conferenceCall(conferenceCall):
            var ids: [Int64] = []
            if let peer = message.peers[message.id.peerId] {
                ids.append(number(Borusedu(peer)))
            }
            for peerId in conferenceCall.otherParticipants {
                if let peer = message.peers[peerId] {
                    ids.append(number(Borusedu(peer)))
                }
            }
            records.append(TlkRingLogRecord(isIncoming: isIncoming, isVideo: conferenceCall.flags.contains(.isVideo), timestamp: message.timestamp, kind: .group(declined: conferenceCall.flags.contains(.isMissed), duration: conferenceCall.duration, people: ids)))
        default:
            break
        }
    }
    return (records, people)
}

/// The row's title and status the way the old row wrote them.
func tlkRingCallRowText(item: Molofomev, titleFont: UIFont, statusFont: UIFont) -> TlkRingCallRowText {
    let theme = item.presentationData.theme
    let strings = item.presentationData.strings
    let (records, people) = tlkRingCallRecords(messages: item.messages)
    let facts = TlkRingRowFacts.collect(records, now: Int32(Date().timeIntervalSince1970))

    var result = TlkRingCallRowText()
    result.hasOutgoing = facts.hasOutgoing
    result.isVideo = facts.isVideo
    result.groupPeople = facts.groupPeople.compactMap { people[$0] }

    let titleColor = facts.titleIsAlert ? theme.list.itemDestructiveColor : theme.list.itemPrimaryTextColor

    guard let peer = item.topMessage.peers[item.topMessage.id.peerId] else {
        return result
    }
    if result.groupPeople.count > 1 {
        let names = result.groupPeople.map { person -> String in
            if person.id == item.context.account.peerId {
                return strings.DialogList_You
            }
            return person.compactDisplayTitle
        }
        result.title = NSAttributedString(string: TlkRingTitle.group(names: names), font: titleFont, textColor: titleColor)
    } else if let user = peer as? Veponis {
        result.title = NSAttributedString(string: TlkRingTitle.person(firstName: user.firstName, lastName: user.lastName, deletedName: strings.User_DeletedAccount, count: item.messages.count), font: titleFont, textColor: titleColor)
    } else if let group = peer as? Dekulo {
        result.title = NSAttributedString(string: group.title, font: titleFont, textColor: titleColor)
    } else if let channel = peer as? Rovekuzon {
        result.title = NSAttributedString(string: channel.title, font: titleFont, textColor: titleColor)
    }

    let text = TlkRingStatusLine.of(facts).text(wording: TlkRingCallWords(strings: strings), video: facts.isVideo)
    result.status = NSAttributedString(string: text.shown, font: statusFont, textColor: theme.list.itemSecondaryTextColor)
    result.spokenStatus = text.spoken
    return result
}

extension TlkRingRowGeometry.Look {
    init(_ style: Gokepag) {
        switch style {
        case .glass:
            self = .glass
        case .legacy:
            self = .legacy
        }
    }
}
