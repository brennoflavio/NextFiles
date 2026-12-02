import QtQuick 2.7
import "qrc:/NextCommon/UrlHelpers.js" as UrlHelpers

Item {
    id: api
    property int requestGeneration: 0

    signal loaded(string path, var entries, int generation)
    signal failed(string message, int generation)

    function loadRoot(serverUrl, userName, secret) {
        loadPath(serverUrl, userName, secret, "")
    }

    function loadPath(serverUrl, userName, secret, path) {
        var generation = requestGeneration
        var base = UrlHelpers.normalizeServerUrl(serverUrl)
        if (base.length === 0 || userName.length === 0 || secret.length === 0) {
            failed(i18n.tr("Account credentials are incomplete."), generation)
            return
        }
        var cleanPath = normalizePath(path)
        var url = base + "/remote.php/dav/files/" + encodeURIComponent(userName) + encodePath(cleanPath)
        console.log("NextFiles FilesApi PROPFIND path serverUrlConfigured=" + (base.length > 0) + " pathLength=" + cleanPath.length)
        var xhr = new XMLHttpRequest()
        xhr.open("PROPFIND", url)
        xhr.timeout = 15000
        xhr.setRequestHeader("Authorization", "Basic " + Qt.btoa(userName + ":" + secret))
        xhr.setRequestHeader("Depth", "1")
        xhr.setRequestHeader("Content-Type", "application/xml; charset=utf-8")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status < 200 || xhr.status >= 300) {
                console.log("NextFiles FilesApi PROPFIND path failed httpStatus=" + xhr.status)
                failed(i18n.tr("Files request failed with HTTP %1.").arg(xhr.status), generation)
                return
            }
            var entries = parseDavEntries(xhr.responseText, userName, cleanPath)
            console.log("NextFiles FilesApi PROPFIND path success entries=" + entries.length)
            loaded(cleanPath, entries, generation)
        }
        xhr.onerror = function() {
            console.log("NextFiles FilesApi PROPFIND path network error")
            failed(i18n.tr("Files request failed because the network request could not be completed."), generation)
        }
        xhr.ontimeout = function() {
            console.log("NextFiles FilesApi PROPFIND path timeout")
            failed(i18n.tr("Files request timed out."), generation)
        }
        xhr.send("<?xml version=\"1.0\"?><d:propfind xmlns:d=\"DAV:\"><d:prop><d:displayname/><d:getcontentlength/><d:getlastmodified/><d:resourcetype/></d:prop></d:propfind>")
    }

    function parseDavEntries(xml, userName, currentPath) {
        var entries = []
        var responseRe = /<[^:>]*:?response[\s\S]*?<\/[^:>]*:?response>/g
        var matches = String(xml || "").match(responseRe) || []
        var current = normalizePath(currentPath)
        for (var i = 0; i < matches.length; ++i) {
            var block = matches[i]
            var href = textOf(block, "href")
            var name = decodeName(textOf(block, "displayname"))
            var path = pathFromHref(href, userName)
            if (!name || normalizePath(path) === current) {
                continue
            }
            var isFolder = block.indexOf("collection") >= 0
            entries.push({
                "title": name,
                "subtitle": isFolder ? i18n.tr("Folder") : i18n.tr("File"),
                "detail": isFolder ? "" : formatSize(textOf(block, "getcontentlength")),
                "modified": textOf(block, "getlastmodified"),
                "path": normalizePath(path),
                "isFolder": isFolder
            })
        }
        entries.sort(function(a, b) {
            if (a.isFolder !== b.isFolder) return a.isFolder ? -1 : 1
            return String(a.title || "").toLowerCase().localeCompare(String(b.title || "").toLowerCase())
        })
        return entries
    }

    function normalizePath(path) {
        var value = String(path || "")
        value = value.replace(/^\/+/, "").replace(/\/+$/, "")
        return value.length > 0 ? value + "/" : ""
    }

    function encodePath(path) {
        var clean = normalizePath(path)
        if (clean.length === 0) return "/"
        var parts = clean.replace(/\/+$/, "").split("/")
        var encoded = []
        for (var i = 0; i < parts.length; ++i) encoded.push(encodeURIComponent(parts[i]))
        return "/" + encoded.join("/") + "/"
    }

    function pathFromHref(href, userName) {
        var marker = "/remote.php/dav/files/" + encodeURIComponent(userName) + "/"
        var value = String(href || "")
        var index = value.indexOf(marker)
        if (index < 0) return ""
        var rawPath = value.substring(index + marker.length)
        try {
            return decodeURIComponent(rawPath)
        } catch (e) {
            return rawPath
        }
    }

    function formatSize(value) {
        var bytes = parseInt(value || "0", 10)
        if (!bytes) return ""
        if (bytes < 1024) return i18n.tr("%1 B").arg(bytes)
        if (bytes < 1024 * 1024) return i18n.tr("%1 KB").arg(Math.round(bytes / 1024))
        return i18n.tr("%1 MB").arg(Math.round(bytes / 1024 / 1024))
    }

    function escapeRegExp(value) { return String(value).replace(/[.*+?^${}()|[\]\\]/g, "\\$&") }
    function textOf(block, localName) {
        var re = new RegExp("<[^:>]*:?" + localName + "[^>]*>([\\s\\S]*?)<\\/[^:>]*:?" + localName + ">", "i")
        var m = re.exec(block)
        return m ? String(m[1]).replace(/<[^>]+>/g, "").trim() : ""
    }
    function decodeName(value) { return String(value || "").replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"") }
}
