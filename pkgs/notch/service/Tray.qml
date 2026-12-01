pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property string pendingKey: ""
    property int pendingTries: 0

    function norm(s: string): string {
        return (s ?? "").toLowerCase().replace(/_status_icon_\d+$/, "").replace(/[^a-z0-9]/g, "");
    }

    function findWindow(key: string): var {
        if (key.length === 0)
            return null;
        const matches = Hyprland.toplevels.values.filter(w => {
            const appId = norm(w.wayland?.appId ?? w.lastIpcObject?.class ?? "");
            return appId.length > 0 && (appId.includes(key) || key.includes(appId));
        });
        if (matches.length === 0)
            return null;
        return matches.reduce((best, w) => {
            const a = best.lastIpcObject?.focusHistoryID ?? 1e9;
            const b = w.lastIpcObject?.focusHistoryID ?? 1e9;
            return b < a ? w : best;
        });
    }

    function focusWindow(win: var): void {
        const sel = `address:0x${win.address}`;
        Quickshell.execDetached(["hyprctl", "eval", `local a = "${sel}"
local w = hl.get_window(a)
if not w then return end
hl.dispatch(hl.dsp.focus({window = a}))
local m = w.monitor
if w.floating and m then
    local mw, mh = m.width / m.scale, m.height / m.scale
    if w.at.x < m.x or w.at.y < m.y or w.at.x + w.size.x > m.x + mw or w.at.y + w.size.y > m.y + mh then
        hl.dispatch(hl.dsp.window.center({window = a}))
    end
end`]);
    }

    function activate(item: var): void {
        const key = norm(item.id) || norm(item.title);

        if (key === "flameshot") {
            Capture.region();
            return;
        }

        item.activate();
        pendingKey = key;
        pendingTries = 0;
        followUp.restart();
    }

    Timer {
        id: followUp

        interval: 150
        repeat: true
        onTriggered: {
            const win = root.findWindow(root.pendingKey);
            if (win)
                root.focusWindow(win);
            if (win || ++root.pendingTries >= 20) {
                root.pendingKey = "";
                stop();
            }
        }
    }
}
