import QtQuick 2.7
import "AuthCore.js" as AuthCore

Item {
    id: api
    signal loaded(var entries)
    signal failed(string message)

    function loadRoot(serverUrl, userName, secret) {
        var base = AuthCore.normalizeServerUrl(serverUrl)
        if (base.length === 0 || userName.length === 0 || secret.length === 0) {
            failed(i18n.tr("Account credentials are incomplete."))
            return
        }
        var url = base + "/remote.php/dav/files/" + encodeURIComponent(userName) + "/"
        console.log("NextFiles FilesApi PROPFIND root serverUrlConfigured=" + AuthCore.hasValue(base))
        var xhr = new XMLHttpRequest()
        xhr.open("PROPFIND", url)
        xhr.timeout = 15000
        xhr.setRequestHeader("Authorization", "Basic " + Qt.btoa(userName + ":" + secret))
        xhr.setRequestHeader("Depth", "1")
        xhr.setRequestHeader("Content-Type", "application/xml; charset=utf-8")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status < 200 || xhr.status >= 300) {
                console.log("NextFiles FilesApi PROPFIND root failed httpStatus=" + xhr.status)
                failed(i18n.tr("Files request failed with HTTP %1.").arg(xhr.status))
                return
            }
            var entries = parseDavEntries(xhr.responseText, userName)
            console.log("NextFiles FilesApi PROPFIND root success entries=" + entries.length)
            loaded(entries)
        }
        xhr.onerror = function() {
            console.log("NextFiles FilesApi PROPFIND root network error")
            failed(i18n.tr("Files request failed because the network request could not be completed."))
        }
        xhr.ontimeout = function() {
            console.log("NextFiles FilesApi PROPFIND root timeout")
            failed(i18n.tr("Files request timed out."))
        }
        xhr.send("<?xml version=\"1.0\"?><d:propfind xmlns:d=\"DAV:\"><d:prop><d:displayname/><d:getcontentlength/><d:getlastmodified/><d:resourcetype/></d:prop></d:propfind>")
    }

    function parseDavEntries(xml, userName) {
        var entries = []
        var responseRe = /<[^:>]*:?response[\s\S]*?<\/[^:>]*:?response>/g
        var matches = String(xml || "").match(responseRe) || []
        for (var i = 0; i < matches.length; ++i) {
            var block = matches[i]
            var href = textOf(block, "href")
            var name = decodeName(textOf(block, "displayname"))
            if (!name || href.replace(/\/+$/, "").match(new RegExp("/files/" + escapeRegExp(userName) + "$"))) {
                continue
            }
            entries.push({"title": name, "subtitle": block.indexOf("collection") >= 0 ? i18n.tr("Folder") : i18n.tr("File"), "detail": textOf(block, "getlastmodified")})
        }
        return entries
    }

    function escapeRegExp(value) { return String(value).replace(/[.*+?^${}()|[\]\\]/g, "\\$&") }
    function textOf(block, localName) {
        var re = new RegExp("<[^:>]*:?" + localName + "[^>]*>([\\s\\S]*?)<\\/[^:>]*:?" + localName + ">", "i")
        var m = re.exec(block)
        return m ? String(m[1]).replace(/<[^>]+>/g, "").trim() : ""
    }
    function decodeName(value) { return String(value || "").replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"") }
}
