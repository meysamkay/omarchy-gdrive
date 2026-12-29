import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

BarWidget {
    id: root
    moduleName: "meysam.gdrive"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight
    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

    // The gdrive CLI aggregates every profile into this file; the watch
    // service, the dashboard and enable/disable all refresh it. Watching it
    // keeps the icon honest without spawning anything from the bar.
    readonly property var stateFile: WatchedFile {
        path: Quickshell.env("HOME") + "/.local/share" + "/gdrive-mount/state.json"
    }

    readonly property var snapshot: {
        const raw = stateFile.text
        if (!raw) return null
        try { return JSON.parse(raw) } catch (error) { return null }
    }
    readonly property var profiles: (snapshot && snapshot.profiles) || ({})
    readonly property var names: Object.keys(profiles)
    readonly property bool anyMounted: names.some(name => profiles[name].mounted)
    property double nowSeconds: Date.now() / 1000
    Timer {
        interval: 10000
        repeat: true
        running: root.anyMounted
        onTriggered: root.nowSeconds = Date.now() / 1000
    }
    readonly property bool stale: anyMounted && (nowSeconds - Number(snapshot.updated || 0) > 30)
    readonly property bool uncertain: stale || names.some(n => profiles[n].mounted && profiles[n].pending === null)
    readonly property int pending: names.reduce((total, name) => total + (profiles[name].pending || 0), 0)
    readonly property bool anyConflict: names.some(name => profiles[name].conflict)

    readonly property string glyph: uncertain || anyConflict ? "\u{f0028}" : pending ? "\u{f063f}" : "\u{f02b6}"
    readonly property bool busy: uncertain || anyConflict || pending > 0
    readonly property bool muted: !anyMounted && !anyConflict && !pending
    readonly property string hint: {
        if (stale) return strings.t("stale")
        if (!names.length) return strings.t("tooltipEmpty")
        var lines = [strings.t("tooltipTitle")]
        for (const name of names) {
            const profile = profiles[name]
            var status = profile.mounted ? strings.t("mounted") : strings.t("disconnected")
            if (profile.mounted && profile.pending) status += " · " + strings.tn("pending", profile.pending).arg(profile.pending)
            if (profile.mounted && profile.pending === null) status += " · " + strings.t("unknown")
            if (profile.conflict) status += " · " + strings.t("conflict")
            lines.push(name + " · " + status)
        }
        return lines.join("\n")
    }

    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: root.glyph
        active: root.busy
        dimmed: root.muted
        tooltipText: root.hint
        onPressed: root.bar.run("if [ -x ~/.local/bin/gdrive ]; then ~/.local/bin/gdrive; elif [ -x /usr/bin/gdrive ]; then /usr/bin/gdrive; else notify-send 'Google Drive Mount' 'Install the companion app to manage accounts.'; fi")
    }
}