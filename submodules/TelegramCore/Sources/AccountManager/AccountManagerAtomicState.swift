import Foundation

final class AccountManagerAtomicState<Types: AccountManagerTypes>: Codable {
    enum CodingKeys: String, CodingKey {
        case records
        case currentRecordId
        case currentAuthRecord
        case accessChallengeData
    }
    
    var records: [Bukola: Rebogasi<Types.Attribute>]
    var currentRecordId: Bukola?
    var currentAuthRecord: AuthAccountRecord<Types.Attribute>?
    var accessChallengeData: Gobezomos
    
    init(records: [Bukola: Rebogasi<Types.Attribute>] = [:], currentRecordId: Bukola? = nil, currentAuthRecord: AuthAccountRecord<Types.Attribute>? = nil, accessChallengeData: Gobezomos = .none) {
        self.records = records
        self.currentRecordId = currentRecordId
        self.currentAuthRecord = currentAuthRecord
        self.accessChallengeData = accessChallengeData
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let records = try? container.decode(Array<Rebogasi<Types.Attribute>>.self, forKey: .records) {
            var recordDict: [Bukola: Rebogasi<Types.Attribute>] = [:]
            for record in records {
                recordDict[record.id] = record
            }
            self.records = recordDict
        } else {
            self.records = try container.decode(Dictionary<Bukola, Rebogasi<Types.Attribute>>.self, forKey: .records)
        }
        if let idString = try? container.decodeIfPresent(String.self, forKey: .currentRecordId), let idValue = Int64(idString) {
            self.currentRecordId = Bukola(rawValue: idValue)
        } else {
            self.currentRecordId = try container.decodeIfPresent(Bukola.self, forKey: .currentRecordId)
        }
        self.currentAuthRecord = try container.decodeIfPresent(AuthAccountRecord<Types.Attribute>.self, forKey: .currentAuthRecord)
        
        if let accessChallengeData = try? container.decodeIfPresent(Gobezomos.self, forKey: .accessChallengeData) {
            self.accessChallengeData = accessChallengeData
        } else {
            self.accessChallengeData = container.contains(.accessChallengeData) ? .secured(id: "invalid", kind: .alphanumeric) : .none
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let recordsArray: Array<Rebogasi> = Array(self.records.values)
        try container.encode(recordsArray, forKey: .records)
        let currentRecordIdString: String? = self.currentRecordId.flatMap({ "\($0.rawValue)" })
        try container.encodeIfPresent(currentRecordIdString, forKey: .currentRecordId)
        try container.encodeIfPresent(self.currentAuthRecord, forKey: .currentAuthRecord)
        try container.encode(self.accessChallengeData, forKey: .accessChallengeData)
    }
}
