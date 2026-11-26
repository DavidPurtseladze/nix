pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import "../state"

Singleton {
    id: root

    readonly property var windows: Hyprland.toplevels.values
    readonly property var trayItems: SystemTray.items ? SystemTray.items.values : []
    property var trayMenus: ({})

    function norm(s: string): string {
        return (s ?? "").toLowerCase().replace(/_status_icon_\d+$/, "").replace(/[^a-z0-9]/g, "");
    }

    function keysFor(entry: DesktopEntry): var {
        const id = entry.id ?? "";
        const bin = (entry.command?.[0] ?? "").split("/").pop();
        return [id, entry.startupClass, entry.name, bin].map(norm).filter(k => k.length > 0);
    }

    function alwaysNew(entry: DesktopEntry): bool {
        return entry.runInTerminal || Strings.testRegexList(Config.alwaysNewApps, entry.id);
    }

    function findWindow(keys: var): var {
        const matches = windows.filter(w => {
            const appId = norm(w.wayland?.appId ?? w.lastIpcObject?.class ?? "");
            return appId.length > 0 && keys.includes(appId);
        });
        if (matches.length === 0)
            return null;
        return matches.reduce((best, w) => {
            const a = best.lastIpcObject?.focusHistoryID ?? 1e9;
            const b = w.lastIpcObject?.focusHistoryID ?? 1e9;
            return b < a ? w : best;
        });
    }

    function findTrayItem(entry: DesktopEntry, keys: var): var {
        const firstWord = norm((entry.name ?? "").split(/\s+/)[0]);
        const all = firstWord.length > 0 ? keys.concat([firstWord]) : keys;
        return trayItems.find(i => all.includes(norm(i.id)) || all.includes(norm(i.title))) ?? null;
    }

    function showEntry(item: var, entry: DesktopEntry, keys: var): var {
        const entries = trayMenus[item.id] ?? [];
        return entries.find(e => {
            if (e.isSeparator)
                return false;
            const text = (e.text ?? "").replace(/&/g, "").trim();
            if (/^(show|restore)\b/i.test(text))
                return true;
            const m = text.match(/^open\s+(.+)$/i);
            if (!m)
                return false;
            const target = norm(m[1]);
            return keys.some(k => k.length > 0 && (target.startsWith(k) || k.startsWith(target)));
        }) ?? null;
    }

    property var pendingKeys: null
    property int pendingTries: 0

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

    function raise(entry: DesktopEntry): bool {
        if (alwaysNew(entry))
            return false;

        const keys = keysFor(entry);

        const win = findWindow(keys);
        if (win) {
            focusWindow(win);
            return true;
        }

        const item = findTrayItem(entry, keys);
        if (item) {
            const show = showEntry(item, entry, keys);
            if (show)
                show.triggered();
            else
                item.activate();
            pendingKeys = keys;
            pendingTries = 0;
            followUp.restart();
            return true;
        }

        return false;
    }

    Timer {
        id: followUp

        interval: 150
        repeat: true
        onTriggered: {
            const win = root.findWindow(root.pendingKeys ?? []);
            if (win)
                root.focusWindow(win);
            if (win || ++root.pendingTries >= 20) {
                root.pendingKeys = null;
                stop();
            }
        }
    }

    Instantiator {
        model: root.trayItems

        delegate: QsMenuOpener {
            required property var modelData

            menu: modelData.menu

            readonly property var entries: children ? children.values : []

            onEntriesChanged: {
                const m = Object.assign({}, root.trayMenus);
                m[modelData.id] = entries;
                root.trayMenus = m;
            }
        }
    }
}
