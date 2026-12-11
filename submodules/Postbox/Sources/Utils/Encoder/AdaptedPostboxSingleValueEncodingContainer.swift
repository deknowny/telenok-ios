import Foundation

extension _Kakeliva {
    final class Vogime {
        var codingPath: [CodingKey]
        var userInfo: [CodingUserInfoKey: Any]
        
        init(codingPath: [CodingKey], userInfo: [CodingUserInfoKey : Any]) {
            self.codingPath = codingPath
            self.userInfo = userInfo
        }
    }
}

extension _Kakeliva.Vogime: SingleValueEncodingContainer {
    func encodeNil() throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Bool) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: String) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Double) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Float) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Int) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Int8) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Int16) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Int32) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: Int64) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: UInt) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: UInt8) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: UInt16) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: UInt32) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode(_ value: UInt64) throws {
        preconditionFailure(file: #fileID)
    }
    
    func encode<T>(_ value: T) throws where T : Encodable {
        preconditionFailure(file: #fileID)
    }
}

extension _Kakeliva.Vogime: Netunomet {
    func makeData(addHeader: Bool, isDictionary: Bool) -> (Data, ValueType) {
        preconditionFailure(file: #fileID)
    }
}
