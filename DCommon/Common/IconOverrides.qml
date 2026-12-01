pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtCore
import Qt.labs.folderlistmodel
import Quickshell

Singleton {
    id: root

    readonly property url folder: `${StandardPaths.writableLocation(StandardPaths.ConfigLocation)}/dms/icons`
    property var files: ({})
    property var _used: ({})

    function source(name, filled) {
        if (!name)
            return "";
        return (filled ? files[name + "-filled"] : undefined) ?? files[name] ?? "";
    }

    function markUsed(name) {
        if (name)
            _used[name] = true;
    }

    function usedNames() {
        return Object.keys(_used).sort();
    }

    function rebuild() {
        const next = {};
        for (let i = 0; i < model.count; i++)
            next[model.get(i, "fileBaseName")] = model.get(i, "fileUrl").toString();
        files = next;
    }

    FolderListModel {
        id: model

        folder: root.folder
        nameFilters: ["*.svg"]
        showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready)
            root.rebuild()
        onCountChanged: root.rebuild()
    }
}
