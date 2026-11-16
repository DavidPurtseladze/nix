pragma Singleton
import Quickshell

// Global Mutable State
Singleton {
    id: root

    property bool wantsAudio: false
    property bool wantsNotification: false
    property bool settingsOpen: false

    property string settingsTab: "control"

    readonly property var tabs: [
        { text: "Control",       icon: "󰕮", value: "control" },
        { text: "Audio",         icon: "󰓃", value: "audio" },
        { text: "Notifications", icon: "󰂚", value: "alerts" },
        { text: "Images",        icon: "󰋩", value: "images" }
    ]
    property string settingsPage: ""
    property var joinTarget: null

    readonly property string notchState: {
        if (wantsAudio)
            return "audio";
        if (settingsOpen)
            return settingsPage !== "" ? "settings." + settingsPage : "settings";
        if (wantsNotification)
            return "notification";
        return "default";
    }

    function open(tab) {
        settingsOpen = true;
        settingsPage = "";
        settingsTab = tab;
    }

    function pickTab(index) {
        if (index < 0 || index >= tabs.length)
            return;
        joinTarget = null;
        settingsPage = "";
        settingsTab = tabs[index].value;
    }

    function cycleTab(step) {
        const current = tabs.findIndex(t => t.value === settingsTab);
        pickTab((current + step + tabs.length) % tabs.length);
    }

    function back() {
        if (joinTarget !== null)
            joinTarget = null;
        else if (settingsOpen && settingsPage !== "")
            settingsPage = "";
        else
            clear();
    }

    function clear() {
        joinTarget = null;
        wantsNotification = false;
        settingsOpen = false;
        settingsPage = "";
        settingsTab = "control";
    }
}
