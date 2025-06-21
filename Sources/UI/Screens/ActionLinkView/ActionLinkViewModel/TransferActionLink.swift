struct TransferContainer: Codable {
    static let version = Version(major: 0, minor: 0)
    var content: TransferActionLink
    private let authorSystemInfo: SystemInfo?

    init(_ actionLink: ActionLink, systemInfo: SystemInfo) {
        content = TransferActionLink(
            title: actionLink.title,
            schemes: actionLink.schemesRaw,
            regexes: actionLink.regexes,
            transformations: actionLink.transformationsRaw,
            keyboards: actionLink.keyboardsRaw
        )
        self.authorSystemInfo = systemInfo
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(Version.self, forKey: .version)
        if version.major > Self.version.major {
            throw JournalError.unsupportedVersion()
        }
        content = try container.decode(TransferActionLink.self, forKey: .content)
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
        var minor: Int
    }

    struct TransferActionLink: Codable {
        var title: String
        var schemes: [String: String]
        var regexes: [String]
        var transformations: [String: [String: String]]
        var keyboards: [String: Int8]
    }
}
