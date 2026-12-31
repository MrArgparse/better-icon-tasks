/*
    The number in a badge, used by the window count and the unread messages.

    SPDX-FileCopyrightText: 2026 MrArgparse
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami

Text {
    id: root

    required property Item badgeTask
    required property int count
    property string fullText: count
    // Large numbers are made smaller, or else shortened, if another badge is next to this one
    property real availableWidth: Infinity

    // The badge has to be this wide
    readonly property real badgeWidth: Math.max(badgeTask.badgeSize, Math.min(naturalWidth(text), availableWidth))

    function naturalWidth(text: string): real {
        return badgeTask.badgeWidth(metrics.advanceWidth(text));
    }

    // How much smaller the text has to be to fit
    function textScale(text: string): real {
        return naturalWidth(text) <= availableWidth ? 1 : (availableWidth - badgeTask.badgePadding) / metrics.advanceWidth(text);
    }

    text: {
        const shorter = count > 99 ? ["99+", "9+", "•"] : count > 9 ? ["9+", "•"] : [];
        const texts = [fullText, ...shorter];
        return texts.find(text => textScale(text) >= 0.7) ?? texts[texts.length - 1];
    }
    textFormat: Text.PlainText
    font.family: metrics.font.family
    font.pixelSize: Math.floor(metrics.font.pixelSize * textScale(text))
    font.bold: true

    // Whole pixels are too coarse for something this small
    font.hintingPreference: Font.PreferNoHinting
    renderType: Text.QtRendering

    // Centers what is visible. Anchors would center the digits with the empty space around
    // them, and round to whole pixels, so that the number looks off-center.
    x: (parent.width - ink.width) / 2 - ink.x
    y: (parent.height - ink.height) / 2 - ink.y - baselineOffset

    readonly property rect ink: {
        const zoom = shape.font.pixelSize / font.pixelSize;
        const across = shape.tightBoundingRect;
        const down = digit.tightBoundingRect;
        return Qt.rect(across.x / zoom, down.y / zoom, across.width / zoom, down.height / zoom);
    }

    // Measured large, because Qt rounds these to whole pixels
    TextMetrics {
        id: shape
        font.family: root.font.family
        font.pixelSize: root.font.pixelSize * 16
        font.bold: true
        font.hintingPreference: Font.PreferNoHinting
        text: root.text
    }

    TextMetrics {
        id: digit
        font: shape.font
        text: "0"
    }

    FontMetrics {
        id: metrics
        font.family: Kirigami.Theme.defaultFont.family
        font.pixelSize: Math.round(root.badgeTask.badgeSize * 0.72)
        font.bold: true
        font.hintingPreference: Font.PreferNoHinting
    }
}
