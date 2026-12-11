import Foundation

/// `TLApiSchemaData.swift`: the compressed schema table (base64 in a string literal, which keeps
/// the compiler fast where a byte-array literal of this size would not), with its counts and hash.
/// TelegramApi's runtime (Sources/TLSchema.swift) decodes it on first use.
enum SchemaDataGenerator {
    static func generate(layout: TLSchemaLayout, schemaHash: UInt64) throws -> [String: String] {
        let p = layout.classPrefix
        let compressed = try SchemaBlob.compress(try SchemaBlob.encodeImage(layout: layout, schemaHash: schemaHash))
        var source = SchemaBlob.source(compressed: compressed, classPrefix: p)
        // TelegramApi's tests compare these with the rest of the generated Swift (SchemaTableTests).
        source += "\n"
        source += "let \(p)TypeCount: UInt32 = \(layout.types.count)\n"
        source += "let \(p)ConstructorCount: UInt32 = \(layout.types.flatMap(\.constructors).count)\n"
        source += "let \(p)FunctionCount: UInt32 = \(layout.functions.count)\n"
        source += "let \(p)SchemaHash: UInt64 = 0x\(String(schemaHash, radix: 16))\n"
        return ["\(p)SchemaData.swift": source]
    }
}
