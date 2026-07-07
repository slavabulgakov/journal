enum SettingsTabScreen: Hashable {
    case customFieldDefinitions
    case callerIDSettings
    case customFieldDefinition(EntityID<CustomFieldDefinition>)
}
