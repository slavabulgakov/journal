struct Help: Decodable {
    let topics: [Topic]
    let sections: [Section]

    struct Section: Identifiable, Decodable {
        let id: String
        let header: String
        let footer: String
        let topicIDs: [String]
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
        }
    }

    enum Tag: String, Decodable {
        case folders
        case notes
    }
}
