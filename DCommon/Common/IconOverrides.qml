pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtCore
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property url parentFolder: `${StandardPaths.writableLocation(StandardPaths.ConfigLocation)}/dms`
    readonly property url folder: `${parentFolder}/icons`
    readonly property bool folderExists: parentModel.count >= 0 && parentModel.indexOf(folder) >= 0
    property var files: ({})
    property var revs: ({})
    property var _used: ({})

    function source(name, filled) {
        if (!name)
            return "";
        const key = filled && files[name + "-filled"] ? name + "-filled" : name;
        return files[key] ? `${files[key]}?rev=${revs[key] ?? 0}` : "";
    }

    function bump(key) {
        revs = Object.assign({}, revs, {
            [key]: (revs[key] ?? 0) + 1
        });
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
        for (let i = 0; folderExists && i < dirModel.count; i++) {
            const name = dirModel.get(i, "fileName") || "";
            const path = dirModel.get(i, "filePath") || "";
            if (name && path)
                next[name.replace(/\.svg$/i, "")] = "file://" + path;
        }
        files = next;
        console.info("IconOverrides: scan", folder, "exists", folderExists, "status", dirModel.status, "count", dirModel.count, "overrides", Object.keys(next).length);
    }

    onFolderExistsChanged: rebuild()

    FolderListModel {
        id: parentModel

        folder: root.parentFolder
        showFiles: false
    }

    FolderListModel {
        id: dirModel

        folder: root.folderExists ? root.folder : root.parentFolder
        nameFilters: ["*.svg"]
        showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready)
            root.rebuild()
        onCountChanged: root.rebuild()
    }

    Instantiator {
        model: Object.keys(root.files)

        FileView {
            required property string modelData

            path: root.files[modelData].replace("file://", "")
            watchChanges: true
            printErrors: false
            onFileChanged: root.bump(modelData)
        }
    }
}
