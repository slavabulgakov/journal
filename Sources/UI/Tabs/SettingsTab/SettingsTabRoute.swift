enum SettingsTabRoute: Hashable {
    case customFieldDefinitions
    case callerIDSettings
    case customFieldDefinition(EntityID<CustomFieldDefinition>)
    case help
}
