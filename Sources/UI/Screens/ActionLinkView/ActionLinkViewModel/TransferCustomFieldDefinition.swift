struct TransferContainer: Codable {
    static let version = Version(major: 0, minor: 0)
    var content: TransferCustomFieldDefinition
    private let authorSystemInfo: SystemInfo?

    init(_ customFieldDefinition: CustomFieldDefinition, systemInfo: SystemInfo) {
        content = TransferCustomFieldDefinition(
            name: customFieldDefinition.name,
            schemes: customFieldDefinition.schemesRaw,
            regexes: customFieldDefinition.regexes,
            transformConfig: customFieldDefinition.transformConfigRaw,
            keyboards: customFieldDefinition.keyboardsRaw
        )
        authorSystemInfo = systemInfo
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(Version.self, forKey: .version)
        if version.major > Self.version.major {
            let text = "The file format is not supported by this version of the app. Please update the app to the latest version."
            throw JournalError.expected(localizedDescription: text)
        }
        content = try container.decode(TransferCustomFieldDefinition.self, forKey: .content)
        authorSystemInfo = nil
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(Self.version, forKey: .version)
        try container.encode(authorSystemInfo, forKey: .authorSystemInfo)
        try container.encode(self.content, forKey: .content)
    }

    private enum CodingKeys: String, CodingKey {
        case version
        case content
        case authorSystemInfo
    }

    struct Version: Codable {
        var major: Int

        // periphery:ignore
        var minor: Int
    }

    struct TransferCustomFieldDefinition: Codable {
        var name: String
        /*
         намеренно не добавляю normalizedName чтобы нормализация строки всегда
         происходила в приложении перед сохранением CustomFieldDefinition в локальную бд.
        */
        var schemes: [[String: String]]
        var regexes: [String]
        var transformConfig: [String: [[String: String]]]
        var keyboards: [String: Int8]
    }
}
