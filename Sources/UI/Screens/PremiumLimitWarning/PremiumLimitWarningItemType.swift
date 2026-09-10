enum PremiumLimitWarningItemType: String, CustomStringConvertible {
    var description: String {
        rawValue
    }

    case notes
    case folders = "custom folders"
}
