struct Help: Decodable {
    let sections: [Section]

    struct Section: Identifiable, Decodable {
        let id: String
        let header: String
        let footer: String
        let topics: [Topic]
    }

    struct Topic: Identifiable, Decodable {
        let id: String
        let tags: [Tag]
        let title: String
        let icon: String?
        let kind: Kind

        enum Kind: Decodable {
            case video(path: String)
            case text(path: String)
            case unknown(String?)

            private struct Payload: Decodable {
                let path: String
            }

            private struct DynamicCodingKey: CodingKey {
                let stringValue: String
                let intValue: Int?

                init?(stringValue: String) {
                    self.stringValue = stringValue
                    self.intValue = nil
                }

                init?(intValue: Int) {
                    self.stringValue = "\(intValue)"
                    self.intValue = intValue
                }
            }

            init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: DynamicCodingKey.self)
                guard let key = container.allKeys.first else {
                    self = .unknown(nil)
                    return
                }

                switch key.stringValue {
                case "video":
                    self = .video(path: try container.decode(Payload.self, forKey: key).path)
                case "text":
                    self = .text(path: try container.decode(Payload.self, forKey: key).path)
                default:
                    self = .unknown(key.stringValue)
                }
            }

            var isSupported: Bool {
                switch self {
                case .video, .text:
                    true
                case .unknown:
                    false
                }
            }
        }
    }

    enum Tag: RawRepresentable, Decodable, Equatable {
        case folders
        case notes
        case unknown(String)

        init(rawValue: String) {
            switch rawValue {
            case "folders":
                self = .folders
            case "notes":
                self = .notes
            default:
                self = .unknown(rawValue)
            }
        }

        var rawValue: String {
            switch self {
            case .folders:
                "folders"
            case .notes:
                "notes"
            case .unknown(let value):
                value
            }
        }

        init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            self = Tag(rawValue: try container.decode(String.self))
        }
    }
}
