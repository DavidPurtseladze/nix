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

    function raise(entry: DesktopEntry): bool {
        if (alwaysNew(entry))
            return false;

        const keys = keysFor(entry);

        const win = findWindow(keys);
        if (win) {
            Quickshell.execDetached(["hyprctl", "eval", `hl.dispatch(hl.dsp.focus({window="address:0x${win.address}"}))`]);
            return true;
        }

        const item = findTrayItem(entry, keys);
        if (item) {
            const show = showEntry(item, entry, keys);
            if (show)
                show.triggered();
            else
                item.activate();
            return true;
        }

        return false;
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
