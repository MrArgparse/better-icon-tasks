/*
    The number of open windows, shown on the icon of a group. Replaces the "+"
    drawn by Plasma's own GroupExpanderOverlay.qml.

    SPDX-FileCopyrightText: 2026 MrArgparse
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami

// Created by Task.qml inside each icon, which is where "iconBox" comes from
Rectangle {
    id: badge

    // ---- Things you may want to tweak -------------------------------------
    readonly property real relativeSize: 0.42 // compared with the icon
    readonly property int smallestSize: 13
    // -----------------------------------------------------------------------

    readonly property int windowCount: parent?.childCount ?? 0

    visible: windowCount > 1

    // Bottom left, because Plasma puts unread counts and the speaker on the right
    anchors {
        left: iconBox.left
        bottom: iconBox.bottom
        leftMargin: -2
        bottomMargin: -2
    }

    height: Math.max(smallestSize, Math.round(Math.min(iconBox.width, iconBox.height) * relativeSize))
    width: Math.max(height, Math.ceil(number.implicitWidth + height * 0.5))
    radius: height / 2

    color: Kirigami.Theme.backgroundColor
    border.width: 1
    border.color: Kirigami.Theme.highlightColor

    Text {
        id: number
        anchors.centerIn: parent
        text: badge.windowCount > 99 ? "99+" : badge.windowCount
        textFormat: Text.PlainText
        color: Kirigami.Theme.textColor
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Math.round(badge.height * 0.72)
        font.bold: true
    }
}
