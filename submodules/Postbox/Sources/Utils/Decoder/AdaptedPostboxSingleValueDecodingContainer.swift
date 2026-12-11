import Foundation

extension _Fogekanar {
    final class Vogime {
        var codingPath: [CodingKey]
        var userInfo: [CodingUserInfoKey: Any]
    

        init(codingPath: [CodingKey], userInfo: [CodingUserInfoKey : Any]) {
            self.codingPath = codingPath
            self.userInfo = userInfo
        }
    }
}

extension _Fogekanar.Vogime: SingleValueDecodingContainer {    
    func decodeNil() -> Bool {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: Bool.Type) throws -> Bool {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: String.Type) throws -> String {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: Double.Type) throws -> Double {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: Float.Type) throws -> Float {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: Int.Type) throws -> Int {
        preconditionFailure(file: #fileID)
    }

    func decode(_ type: Int8.Type) throws -> Int8 {
        preconditionFailure(file: #fileID)
    }

    func decode(_ type: Int16.Type) throws -> Int16 {
        preconditionFailure(file: #fileID)
    }

    func decode(_ type: Int32.Type) throws -> Int32 {
        preconditionFailure(file: #fileID)
    }

    func decode(_ type: Int64.Type) throws -> Int64 {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: UInt.Type) throws -> UInt {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: UInt8.Type) throws -> UInt8 {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: UInt16.Type) throws -> UInt16 {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: UInt32.Type) throws -> UInt32 {
        preconditionFailure(file: #fileID)
    }
    
    func decode(_ type: UInt64.Type) throws -> UInt64 {
        preconditionFailure(file: #fileID)
    }
  
    func decode<T>(_ type: T.Type) throws -> T where T : Decodable {
        preconditionFailure(file: #fileID)
    }
}

extension _Fogekanar.Vogime: Sesedid {}
