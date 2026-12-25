import QtQuick

QtObject {
    id: theme

    // Surfaces
    readonly property color bgCanvas: "#171717"
    readonly property color bgSurface: "#262626"
    readonly property color bgSurfaceElevated: "#2F2F2F"
    readonly property color bgInsetTrough: "#141414"

    // Borders
    readonly property color borderSubtle: "#333333"
    readonly property color borderCard: "#3D3D3D"
    readonly property color borderActive: "#0A70F5"

    // Semantic accents
    readonly property color accentBlue: "#0A70F5"
    readonly property color accentBlueHover: "#1E82FF"
    readonly property color accentBluePressed: "#0040A3"
    readonly property color accentCyan: "#00E5FF"
    readonly property color statusSuccess: "#00E575"
    readonly property color statusWarning: "#EAB308"
    readonly property color statusDanger: "#EF4444"

    // Typography
    readonly property color textPrimary: "#FFFFFF"
    readonly property color textSecondary: "#A4A4A4"
    readonly property color textMuted: "#717784"
    readonly property color textDisabled: "#5C5C5C"

    readonly property string fontFamily: "Inter, -apple-system, Roboto, sans-serif"
    readonly property string fontMono: "JetBrains Mono, SF Mono, Menlo, monospace"

    readonly property int fontSizeTitle: 22
    readonly property int fontSizeSubtitle: 15
    readonly property int fontSizeBody: 13
    readonly property int fontSizeSmall: 12
    readonly property int fontSizeTiny: 10

    // Spacing & Radii
    readonly property int spacingTiny: 4
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 12
    readonly property int spacingLarge: 16
    readonly property int spacingXlarge: 20

    readonly property int radiusSmall: 4
    readonly property int radiusCard: 6
    readonly property int radiusButton: 4
    readonly property int radiusPill: 999
}
