/*
    SPDX-FileCopyrightText: 2017 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later

    Modified in December 2026 for Better Icon Tasks.
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.private.volume as PlasmaPa

QtObject {
    id: pulseAudio

    signal streamsChanged()

    readonly property /*PlasmaPa.GlobalConfig*/ QtObject globalConfig: PlasmaPa.GlobalConfig { }

    // It's a JS object so we can do key lookup and don't need to take care of filtering duplicates.
    property var pidMatches: new Set()

    // TODO Evict cache at some point, preferably if all instances of an application closed.
    function registerPidMatch(appName: string) {
        if (!hasPidMatch(appName)) {
            pidMatches.add(appName);

            // In case this match is new, notify that streams might have changed.
            // This way we also catch the case when the non-playing instance
            // shows up first.
            // Only notify if we changed to avoid infinite recursion.
            streamsChanged();
        }
    }

    function hasPidMatch(appName: string): bool {
        return pidMatches.has(appName);
    }

    function findStreams(key: string, value: var): /*[QtObject]*/ var {
        return findStreamsFn(stream => stream[key] === value);
    }

    function findStreamsFn(fn: var): var {
        const streams = [];
        for (let i = 0, count = instantiator.count; i < count; ++i) {
            const stream = instantiator.objectAt(i);
            if (fn(stream)) {
                streams.push(stream);
            }
        }
        return streams;
    }

    function streamsForAppId(appId: string): /*[QtObject]*/ var {
        return findStreams("portalAppId", appId);
    }

    function streamsForAppName(appName: string): /*[QtObject]*/ var {
        return findStreams("appName", appName);
    }

    function streamsForPid(pid: int): /*[QtObject]*/ var {
        // skip stream that has portalAppId
        // app using portal may have a sandbox pid
        const streams = findStreamsFn(stream => stream.pid === pid && !stream.portalAppId);

        if (streams.length === 0) {
            for (let i = 0, length = instantiator.count; i < length; ++i) {
                const stream = instantiator.objectAt(i) as StreamDelegate;

                if (stream.parentPid === -1) {
                    stream.parentPid = backend.parentPid(stream.pid);
                }

                if (stream.parentPid === pid) {
                    streams.push(stream);
                }
            }
        }

        return streams;
    }

    // The streams of one window. Used for the panel icons and the window list.
    function streamsForWindow(appId: string, pid: int, appName: string): /*[QtObject]*/ var {
        let streams = [];

        // Check appid first for app using portal
        // https://docs.pipewire.org/page_portal.html
        if (appId) {
            streams = streamsForAppId(appId);
        }

        if (!streams.length) {
            streams = streamsForPid(pid);
            if (streams.length) {
                registerPidMatch(appName);
            } else if (!hasPidMatch(appName)) {
                // We only want to fall back to appName matching if we never managed to map
                // a PID to an audio stream window. Otherwise if you have two instances of
                // an application, one playing and the other not, it will look up appName
                // for the non-playing instance and erroneously show an indicator on both.
                streams = streamsForAppName(appName);
            }
        }

        return streams;
    }

    // QtObject has no default property, hence adding the Instantiator to one explicitly.
    readonly property Instantiator instantiator: Instantiator {
        model: PlasmaPa.PulseObjectFilterModel {
            filters: [ { role: "VirtualStream", value: false } ]
            sourceModel: PlasmaPa.SinkInputModel {}
        }

        component StreamDelegate: QtObject {
            id: delegate
            required property var model
            onPidChanged: Qt.callLater(pulseAudio.streamsChanged)
            onPortalAppIdChanged: Qt.callLater(pulseAudio.streamsChanged)
            onNameChanged: Qt.callLater(pulseAudio.streamsChanged)
            readonly property int pid: model.Client?.properties["application.process.id"] ?? 0
            // Determined on demand.
            property int parentPid: -1
            readonly property string appName: model.Client?.properties["application.name"] ?? ""
            readonly property string portalAppId: model.Client?.properties["pipewire.access.portal.app_id"] ?? ""
            // Set by the application. Browsers may use the title of the tab.
            readonly property string name: model.Name ?? ""

            // The sound server takes a moment to confirm a change, so show what was
            // asked for until it does: 1 = mute, 0 = unmute, -1 = nothing pending.
            property int pendingMute: -1
            readonly property bool serverMuted: model.Muted
            readonly property bool muted: pendingMute === -1 ? serverMuted : pendingMute === 1
            onServerMutedChanged: {
                if (serverMuted === (pendingMute === 1)) {
                    pendingMute = -1;
                }
            }
            // In case the sound server never confirms it
            readonly property Timer pendingMuteTimer: Timer {
                interval: 1000
                onTriggered: delegate.pendingMute = -1
            }
            function requestMute(mute: bool): void {
                pendingMute = mute ? 1 : 0;
                pendingMuteTimer.restart();
                model.Muted = mute;
            }
            // whether there is nothing actually going on on that stream
            readonly property bool corked: model.Corked
            readonly property int volume: model.Volume

            function mute(): void {
                requestMute(true);
            }
            function unmute(): void {
                requestMute(false);
            }
        }

        delegate: StreamDelegate { }

        onObjectAdded: (index, object) => pulseAudio.streamsChanged()
        onObjectRemoved: (index, object) => pulseAudio.streamsChanged()
    }

    readonly property int minimalVolume: PlasmaPa.PulseAudio.MinimalVolume
    readonly property int normalVolume: PlasmaPa.PulseAudio.NormalVolume
}
