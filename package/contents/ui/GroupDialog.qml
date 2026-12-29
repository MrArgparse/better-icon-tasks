/*
    The popup shown when a grouped icon is clicked. Replaces Plasma's own
    GroupDialog.qml; all it does is put WindowList.qml in a window.

    SPDX-FileCopyrightText: 2012-2013 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2021 Fushan Wen <qydwhotmail@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later

    Modified in December 2026 for Better Icon Tasks.
*/
pragma ComponentBehavior: Bound

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// "tasks" and "tasksModel" come from main.qml
PlasmaCore.PopupPlasmaWindow {
    id: groupDialog

    width: mouseHandler.implicitWidth + leftPadding + rightPadding
    height: mouseHandler.implicitHeight + topPadding + bottomPadding

    animated: true
    removeBorderStrategy: Plasmoid.location === PlasmaCore.Types.Floating
        ? PlasmaCore.AppletPopup.AtScreenEdges
        : PlasmaCore.AppletPopup.AtScreenEdges | PlasmaCore.AppletPopup.AtPanelEdges
    margin: (Plasmoid.containmentDisplayHints & PlasmaCore.Types.ContainmentPrefersFloatingApplets) ? Kirigami.Units.largeSpacing : 0

    popupDirection: switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge:
            return Qt.BottomEdge
        case PlasmaCore.Types.LeftEdge:
            return Qt.RightEdge
        case PlasmaCore.Types.RightEdge:
            return Qt.LeftEdge
        default:
            return Qt.TopEdge
    }

    property int oldAppletStatus: PlasmaCore.Types.UnknownStatus

    function selectActiveWindow(): void {
        for (let i = 0; i < windowList.count; ++i) {
            if (windowList.childIndex(i) === tasksModel.activeTask) {
                windowList.view.positionViewAtIndex(i, ListView.Contain);
                windowList.view.currentIndex = i;
                return;
            }
        }
    }

    // Close when focus moves elsewhere, unless a file is being dragged over us
    Timer {
        id: closeTimer
        interval: 100
        onTriggered: {
            if (!groupDialog.active && !mouseHandler.containsDrag) {
                groupDialog.visible = false;
            }
        }
    }
    onActiveChanged: {
        if (!active) {
            closeTimer.restart();
        }
    }

    mainItem: MouseHandler { // Lets files be dragged onto a window in the list
        id: mouseHandler

        implicitWidth: windowList.implicitWidth
        implicitHeight: windowList.implicitHeight

        target: windowList.view
        isGroupDialog: true
        handleWheelEvents: false

        onContainsDragChanged: {
            if (!containsDrag && !groupDialog.active) {
                groupDialog.visible = false;
            }
        }

        Keys.onEscapePressed: groupDialog.visible = false

        WindowList {
            id: windowList
            anchors.fill: parent
            groupTask: groupDialog.visualParent
            tasksRoot: tasks
            onPicked: groupDialog.visible = false
            onCountChanged: {
                if (count === 0) {
                    groupDialog.visible = false;
                }
            }
        }
    }

    // Not a binding: the window must not appear before visualParent is set
    Component.onCompleted: {
        // Measure the titles first: a window resized right after it appears sometimes
        // keeps its old size, which was too narrow for any title
        windowList.view.forceLayout();
        windowList.measureText();
        visible = true;
    }

    onVisibleChanged: {
        if (visible) {
            oldAppletStatus = Plasmoid.status;
            Plasmoid.status = PlasmaCore.Types.RequiresAttentionStatus; // keeps an auto-hiding panel open

            requestActivate();
            windowList.view.forceActiveFocus();
            Qt.callLater(selectActiveWindow);
        } else {
            Plasmoid.status = oldAppletStatus;
            tasks.cancelHighlightWindows();
            tasks.groupDialog = null;
            destroy();
        }
    }
}
