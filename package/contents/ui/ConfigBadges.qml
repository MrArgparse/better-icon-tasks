/*
    Settings page for the badges on the icons: which corner they are in, and their colors.

    SPDX-FileCopyrightText: 2026 MrArgparse
    SPDX-License-Identifier: GPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

KCMUtils.SimpleKCM {
    id: root

    property int cfg_windowCountCorner
    property int cfg_unreadCorner
    property int cfg_soundCorner

    // Empty = follow the theme
    property string cfg_windowCountFillColor
    property string cfg_windowCountOutlineColor
    property string cfg_windowCountContentColor
    property string cfg_unreadFillColor
    property string cfg_unreadOutlineColor
    property string cfg_unreadContentColor
    property string cfg_soundFillColor
    property string cfg_soundOutlineColor
    property string cfg_soundContentColor

    readonly property list<string> colorNames: [
        "cfg_windowCountFillColor", "cfg_windowCountOutlineColor", "cfg_windowCountContentColor",
        "cfg_unreadFillColor", "cfg_unreadOutlineColor", "cfg_unreadContentColor",
        "cfg_soundFillColor", "cfg_soundOutlineColor", "cfg_soundContentColor"
    ]

    // Two badges cannot share a corner, so they swap places
    function moveBadge(badge: string, corner: int): void {
        const other = ["cfg_windowCountCorner", "cfg_soundCorner", "cfg_unreadCorner"]
            .find(name => name !== badge && root[name] === corner);
        if (other) {
            root[other] = root[badge];
        }
        root[badge] = corner;
    }

    component CornerBox: QQC2.ComboBox {
        required property string badge
        model: [
            i18nc("@item:inlistbox corner of an icon", "Top left"),
            i18nc("@item:inlistbox corner of an icon", "Top right"),
            i18nc("@item:inlistbox corner of an icon", "Bottom left"),
            i18nc("@item:inlistbox corner of an icon", "Bottom right")
        ]
        currentIndex: root[badge]
        onActivated: index => {
            root.moveBadge(badge, index);
            currentIndex = Qt.binding(() => root[badge]);
        }
    }

    component ColorChoice: RowLayout {
        id: choice

        required property string setting
        required property color suggestion // what the button starts with
        required property string description
        readonly property bool chosen: root[setting] !== ""

        spacing: Kirigami.Units.smallSpacing

        QQC2.CheckBox {
            Accessible.name: choice.description
            checked: choice.chosen
            onToggled: {
                root[choice.setting] = checked ? choice.suggestion.toString() : "";
                checked = Qt.binding(() => choice.chosen);
            }
        }

        KQuickControls.ColorButton {
            id: button
            enabled: choice.chosen
            dialogTitle: choice.description
            color: choice.chosen ? root[choice.setting] : choice.suggestion
            onAccepted: color => {
                root[choice.setting] = color.toString();
                button.color = Qt.binding(() => choice.chosen ? root[choice.setting] : choice.suggestion);
            }
        }
    }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        GridLayout {
            Layout.alignment: Qt.AlignHCenter
            columns: 5
            columnSpacing: Kirigami.Units.gridUnit
            rowSpacing: Kirigami.Units.largeSpacing

            Item {
                implicitWidth: 1
                implicitHeight: 1
            }
            QQC2.Label {
                text: i18nc("@title:column corner where a badge is shown", "Position")
            }
            QQC2.Label {
                text: i18nc("@title:column color inside a badge", "Fill")
            }
            QQC2.Label {
                text: i18nc("@title:column color around a badge", "Outline")
            }
            QQC2.Label {
                text: i18nc("@title:column color of the number or symbol in a badge", "Number or symbol")
            }

            QQC2.Label {
                Layout.alignment: Qt.AlignRight
                text: i18nc("@label row of badge settings", "Open windows:")
            }
            CornerBox {
                badge: "cfg_windowCountCorner"
            }
            ColorChoice {
                setting: "cfg_windowCountFillColor"
                suggestion: "#202326"
                description: i18nc("@title:window", "Fill of the Open Windows Badge")
            }
            ColorChoice {
                setting: "cfg_windowCountOutlineColor"
                suggestion: "#fcfcfc"
                description: i18nc("@title:window", "Outline of the Open Windows Badge")
            }
            ColorChoice {
                setting: "cfg_windowCountContentColor"
                suggestion: "#fcfcfc"
                description: i18nc("@title:window", "Number of Open Windows")
            }

            QQC2.Label {
                Layout.alignment: Qt.AlignRight
                text: i18nc("@label row of badge settings", "Unread messages:")
            }
            CornerBox {
                badge: "cfg_unreadCorner"
            }
            ColorChoice {
                setting: "cfg_unreadFillColor"
                suggestion: Kirigami.Theme.highlightColor
                description: i18nc("@title:window", "Fill of the Unread Messages Badge")
            }
            ColorChoice {
                setting: "cfg_unreadOutlineColor"
                suggestion: Kirigami.Theme.highlightColor
                description: i18nc("@title:window", "Outline of the Unread Messages Badge")
            }
            ColorChoice {
                setting: "cfg_unreadContentColor"
                suggestion: "#fcfcfc"
                description: i18nc("@title:window", "Number of Unread Messages")
            }

            QQC2.Label {
                Layout.alignment: Qt.AlignRight
                text: i18nc("@label row of badge settings", "Sound:")
            }
            CornerBox {
                badge: "cfg_soundCorner"
            }
            ColorChoice {
                setting: "cfg_soundFillColor"
                suggestion: "#202326"
                description: i18nc("@title:window", "Fill of the Sound Badge")
            }
            ColorChoice {
                setting: "cfg_soundOutlineColor"
                suggestion: Kirigami.Theme.highlightColor
                description: i18nc("@title:window", "Outline of the Sound Badge")
            }
            ColorChoice {
                setting: "cfg_soundContentColor"
                suggestion: "#fcfcfc"
                description: i18nc("@title:window", "Symbol of the Sound Badge")
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: i18nc("@info", "Colors that are not checked follow your theme and accent color.")
        }

        QQC2.Button {
            Layout.alignment: Qt.AlignHCenter
            icon.name: "edit-undo"
            text: i18nc("@action:button", "Reset All Colors")
            enabled: root.colorNames.some(name => root[name] !== "")
            onClicked: root.colorNames.forEach(name => root[name] = "")
        }
    }
}
