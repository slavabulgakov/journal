struct Help: Decodable {
    let topics: [Topic]
    let sections: [Section]

    struct Section: Identifiable, Decodable {
        let id: String
        let header: String
        let footer: String
        let topics: [Topic]

        struct Topic: Decodable {
            let id: String
            let tags: [Tag]
        }
    }

    struct Topic: Identifiable, Decodable {
        let id: String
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
        case actions
        case callerID = "caller-id"
    }
}
