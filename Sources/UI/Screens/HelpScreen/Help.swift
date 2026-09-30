struct Help: Decodable {
    let topics: [Topic]

    struct Topic: Identifiable, Decodable {
        let id: String
        let tags: [Tag]
        let title: String
        let icon: String?
        let kind: Kind

        enum Kind: Decodable {
            case video(path: String)
            case text(path: String)
        }
    }

    enum Tag: String, Decodable {
        case folders
        case notes
    }
}
