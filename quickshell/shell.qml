import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

//@pragma AppId ai-widget

ShellRoot {
    id: root

    // =========================================================
    // THEME
    // =========================================================

    property color themeSurface: "#131317"
    property color themeSurfaceContainer: "#1f1f23"
    property color themeSurfaceContainerHigh: "#2a2a2e"
    property color themePrimary: "#bac3ff"
    property color themeOnPrimary: "#232c60"
    property color themeOnSurface: "#e4e1e7"
    property color themeOnSurfaceVariant: "#c6c5d1"
    property color themeOutline: "#90909a"

    // =========================================================
    // UI FONT / TRANSPARENCY
    // =========================================================

    property string uiFontFamily: "JetBrains Mono, Fira Code, monospace"
    property real windowTransparency: 0.88

    // =========================================================
    // MODEL
    // =========================================================

    property string selectedModel: "gemini-3.6-flash"
    property string selectedModelName: "Gemini 3.6 Flash"
    property bool modelMenuOpen: false
    property bool sidebarOpen: false
    property string activeSessionId: ""

    // =========================================================
    // ATTACHMENT
    // =========================================================

    property string attachedImagePath: ""
    property string attachedImageUrl: ""
    property bool attachmentPreviewOpen: false

    // =========================================================
    // ATTACHMENT HELPERS
    // =========================================================

    function isImageFile(path) {
        if (!path || path.length === 0) return false
        const lower = path.toLowerCase()
        return (
            lower.endsWith(".png") || lower.endsWith(".jpg") ||
            lower.endsWith(".jpeg") || lower.endsWith(".webp") ||
            lower.endsWith(".gif") || lower.endsWith(".bmp") ||
            lower.endsWith(".svg")
        )
    }

    function fileName(path) {
        if (!path || path.length === 0) return ""
        const parts = path.split("/")
        return parts.length > 0 ? parts[parts.length - 1] : path
    }

    function fileExtension(path) {
        const name = fileName(path)
        const dot = name.lastIndexOf(".")
        if (dot < 0) return "FILE"
        return name.substring(dot + 1).toUpperCase()
    }

    function fileIcon(path) {
        if (!path || path.length === 0) return "📎"
        const lower = path.toLowerCase()
        if (lower.endsWith(".txt") || lower.endsWith(".md") || lower.endsWith(".log")) return "📄"
        if (lower.endsWith(".py") || lower.endsWith(".js") || lower.endsWith(".qml") ||
            lower.endsWith(".cpp") || lower.endsWith(".c") || lower.endsWith(".h") ||
            lower.endsWith(".lua") || lower.endsWith(".sh")) return "💻"
        if (lower.endsWith(".json") || lower.endsWith(".xml") || lower.endsWith(".yaml") ||
            lower.endsWith(".yml") || lower.endsWith(".csv")) return "📋"
        if (lower.endsWith(".pdf")) return "📕"
        if (lower.endsWith(".doc") || lower.endsWith(".docx") || lower.endsWith(".odt")) return "📝"
        if (lower.endsWith(".xls") || lower.endsWith(".xlsx") || lower.endsWith(".ods")) return "📊"
        if (lower.endsWith(".ppt") || lower.endsWith(".pptx") || lower.endsWith(".odp")) return "📊"
        if (lower.endsWith(".mp4") || lower.endsWith(".mkv") || lower.endsWith(".webm") ||
            lower.endsWith(".mov") || lower.endsWith(".avi")) return "🎬"
        if (lower.endsWith(".mp3") || lower.endsWith(".wav") || lower.endsWith(".flac") ||
            lower.endsWith(".ogg")) return "🎵"
        if (lower.endsWith(".zip") || lower.endsWith(".rar") || lower.endsWith(".7z") ||
            lower.endsWith(".tar") || lower.endsWith(".gz")) return "📦"
        if (lower.endsWith(".png") || lower.endsWith(".jpg") || lower.endsWith(".jpeg") ||
            lower.endsWith(".webp") || lower.endsWith(".gif") || lower.endsWith(".bmp") ||
            lower.endsWith(".svg")) return "🖼️"
        return "📎"
    }

    // =========================================================
    // ESCAPE HTML
    // =========================================================

    function escapeHtml(value) {
        if (value === undefined || value === null) return ""
        return String(value)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#39;")
    }

    // =========================================================
    // LATEX TO HTML
    // =========================================================

    function latexToHtml(formula) {
        if (formula === undefined || formula === null) return ""
        let value = String(formula).trim()

        const symbols = {
            "\\alpha": "α", "\\beta": "β", "\\gamma": "γ", "\\delta": "δ",
            "\\epsilon": "ε", "\\varepsilon": "ε", "\\zeta": "ζ", "\\eta": "η",
            "\\theta": "θ", "\\vartheta": "ϑ", "\\iota": "ι", "\\kappa": "κ",
            "\\lambda": "λ", "\\mu": "μ", "\\nu": "ν", "\\xi": "ξ",
            "\\pi": "π", "\\varpi": "ϖ", "\\rho": "ρ", "\\sigma": "σ",
            "\\varsigma": "ς", "\\tau": "τ", "\\upsilon": "υ", "\\phi": "φ",
            "\\varphi": "φ", "\\chi": "χ", "\\psi": "ψ", "\\omega": "ω",
            "\\Gamma": "Γ", "\\Delta": "Δ", "\\Theta": "Θ", "\\Lambda": "Λ",
            "\\Xi": "Ξ", "\\Pi": "Π", "\\Sigma": "Σ", "\\Phi": "Φ",
            "\\Psi": "Ψ", "\\Omega": "Ω",
            "\\infty": "∞", "\\times": "×", "\\cdot": "·", "\\div": "÷",
            "\\pm": "±", "\\mp": "∓", "\\leq": "≤", "\\le": "≤",
            "\\geq": "≥", "\\ge": "≥", "\\neq": "≠", "\\ne": "≠",
            "\\approx": "≈", "\\equiv": "≡", "\\sim": "∼", "\\propto": "∝",
            "\\rightarrow": "→", "\\to": "→", "\\leftarrow": "←",
            "\\Rightarrow": "⇒", "\\Leftrightarrow": "⇔", "\\mapsto": "↦",
            "\\partial": "∂", "\\nabla": "∇", "\\degree": "°",
            "\\ldots": "…", "\\cdots": "⋯", "\\vdots": "⋮", "\\ddots": "⋱",
            "\\emptyset": "∅", "\\forall": "∀", "\\exists": "∃",
            "\\nexists": "∄", "\\in": "∈", "\\notin": "∉",
            "\\subset": "⊂", "\\supset": "⊃", "\\subseteq": "⊆",
            "\\supseteq": "⊇", "\\cup": "∪", "\\cap": "∩",
            "\\setminus": "∖", "\\oplus": "⊕", "\\otimes": "⊗", "\\odot": "⊙"
        }
        for (const key in symbols) {
            const escaped = key.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
            const regex = new RegExp(escaped, "g")
            value = value.replace(regex, symbols[key])
        }
        value = value.replace(/\\(left|right|displaystyle|textstyle|scriptstyle|scriptscriptstyle)\b/g, "")
        value = value.replace(/\\(mathrm|mathbf|mathit|mathbb|mathcal|mathsf|mathtt)\s*/g, "")
        value = value.replace(/\\text\s*\{([^{}]*)\}/g, "$1")

        // Fractions
        let fracCount = 0
        while (fracCount < 10) {
            const newVal = value.replace(
                /\\frac\s*\{([^{}]*(?:\{[^{}]*\}[^{}]*)*)\}\s*\{([^{}]*(?:\{[^{}]*\}[^{}]*)*)\}/g,
                function(match, num, den) {
                    return "<sup>" + num.trim() + "</sup>⁄<sub>" + den.trim() + "</sub>"
                }
            )
            if (newVal === value) break
            value = newVal
            fracCount++
        }

        // Square root
        let sqrtCount = 0
        while (sqrtCount < 10) {
            const newVal = value.replace(
                /\\sqrt\s*\{([^{}]*(?:\{[^{}]*\}[^{}]*)*)\}/g,
                function(match, content) {
                    return "√(" + content.trim() + ")"
                }
            )
            if (newVal === value) break
            value = newVal
            sqrtCount++
        }

        // Matrix
        value = value.replace(
            /\\begin\{matrix\}([\s\S]*?)\\end\{matrix\}/g,
            function(match, content) {
                const rows = content.trim().split(/\\\\/)
                let html = "<table style='display:inline-table;border-collapse:collapse;border:1px solid " + root.themeOutline + ";'>"
                for (const row of rows) {
                    const cells = row.trim().split(/&/)
                    html += "<tr>"
                    for (const cell of cells) {
                        html += "<td style='padding:4px 8px;text-align:center;border:1px solid " + root.themeOutline + ";'>" + cell.trim() + "</td>"
                    }
                    html += "</tr>"
                }
                html += "</table>"
                return html
            }
        )

        // Integral, Sum, Product, Limit
        value = value.replace(/\\int\s*_\{([^{}]*)\}\s*^\{([^{}]*)\}/g, "∫<sub>$1</sub><sup>$2</sup>")
        value = value.replace(/\\int\s*_\{([^{}]*)\}/g, "∫<sub>$1</sub>")
        value = value.replace(/\\int/g, "∫")
        value = value.replace(/\\sum\s*_\{([^{}]*)\}\s*^\{([^{}]*)\}/g, "Σ<sub>$1</sub><sup>$2</sup>")
        value = value.replace(/\\sum\s*_\{([^{}]*)\}/g, "Σ<sub>$1</sub>")
        value = value.replace(/\\sum/g, "Σ")
        value = value.replace(/\\prod\s*_\{([^{}]*)\}\s*^\{([^{}]*)\}/g, "Π<sub>$1</sub><sup>$2</sup>")
        value = value.replace(/\\prod\s*_\{([^{}]*)\}/g, "Π<sub>$1</sub>")
        value = value.replace(/\\prod/g, "Π")
        value = value.replace(/\\lim\s*_\{([^{}]*)\}/g, "lim<sub>$1</sub>")
        value = value.replace(/\\lim/g, "lim")

        // Superscript / Subscript
        value = value.replace(/\^\{([^{}]+)\}/g, "<sup>$1</sup>")
        value = value.replace(/_\{([^{}]+)\}/g, "<sub>$1</sub>")
        value = value.replace(/\^([A-Za-z0-9+\-=()])/g, "<sup>$1</sup>")
        value = value.replace(/_([A-Za-z0-9])/g, "<sub>$1</sub>")

        value = value.replace(/\b1\/2\b/g, "½")
        value = value.replace(/\b1\/4\b/g, "¼")
        value = value.replace(/\b3\/4\b/g, "¾")

        return value
    }

    // =========================================================
    // MARKDOWN TO HTML
    // =========================================================

    function markdownToHtml(markdown) {
        if (markdown === undefined || markdown === null) return ""

        var text = escapeHtml(String(markdown))

        // Code blocks
        var codeBlocks = []
        text = text.replace(/```[ \t]*([^\n]*)\n([\s\S]*?)```/g, function(match, lang, code) {
            var langLabel = lang.trim() ? "<div style='margin-bottom:6px;'><font color=\"" + root.themeOnSurfaceVariant + "\"><b>" + lang.trim() + "</b></font></div>" : ""
            var html = "<table width='100%' cellspacing='0' cellpadding='0'>" +
                       "<tr><td bgcolor=\"" + root.themeSurface + "\" style='padding:12px 14px;border-radius:8px;'>" +
                       langLabel +
                       "<font face=\"" + root.uiFontFamily + "\" style='font-size:13px;'>" +
                       code.replace(/\n$/, "") +
                       "</font>" +
                       "</td></tr></table>"
            codeBlocks.push(html)
            return "%%%CODEBLOCK%%%"
        })

        // Tables
        text = text.replace(
            /^\|([^\n]+)\|\s*\n\|([\s\-:|]+)\|\s*\n((?:\|([^\n]+)\|\s*\n)+)/gm,
            function(match, headerRow, separatorRow, bodyRows) {
                var headers = headerRow.split("|").filter(function(c) { return c.trim() !== "" }).map(function(c) { return c.trim() })
                var headerCount = headers.length
                var bodyLines = bodyRows.trim().split("\n")
                var rows = []
                for (var ri = 0; ri < bodyLines.length; ri++) {
                    var cells = bodyLines[ri].split("|").filter(function(c) { return c.trim() !== "" }).map(function(c) { return c.trim() })
                    while (cells.length < headerCount) cells.push("")
                    rows.push(cells)
                }
                var html = "<table style='width:100%;border-collapse:collapse;margin:8px 0;font-size:13px;'>"
                html += "<thead><tr style='background:" + root.themeSurfaceContainerHigh + ";'>"
                for (var hi = 0; hi < headers.length; hi++) {
                    html += "<th style='padding:8px 12px;text-align:left;border-bottom:2px solid " + root.themeOutline + ";border-right:1px solid " + root.themeOutline + ";font-weight:bold;'>" + headers[hi] + "</th>"
                }
                html += "</tr></thead>"
                html += "<tbody>"
                for (var r = 0; r < rows.length; r++) {
                    var bgColor = (r % 2 === 0) ? root.themeSurface : root.themeSurfaceContainer
                    html += "<tr style='background:" + bgColor + ";'>"
                    for (var c = 0; c < rows[r].length; c++) {
                        html += "<td style='padding:6px 12px;border-bottom:1px solid " + root.themeOutline + ";border-right:1px solid " + root.themeOutline + ";'>" + rows[r][c] + "</td>"
                    }
                    html += "</tr>"
                }
                html += "</tbody></table>"
                return html
            }
        )

        // Headings
        text = text.replace(/^###[ \t]+(.+)$/gm, "<div style='font-size:15px;font-weight:bold;margin:8px 0 4px 0;'>$1</div>")
        text = text.replace(/^##[ \t]+(.+)$/gm, "<div style='font-size:17px;font-weight:bold;margin:10px 0 4px 0;'>$1</div>")
        text = text.replace(/^#[ \t]+(.+)$/gm, "<div style='font-size:20px;font-weight:bold;margin:12px 0 4px 0;'>$1</div>")

        // Bold/italic/strike
        text = text.replace(/\*\*\*([^*\n]+)\*\*\*/g, "<b><i>$1</i></b>")
        text = text.replace(/___([^_\n]+)___/g, "<b><i>$1</i></b>")
        text = text.replace(/\*\*([^*\n]+)\*\*/g, "<b>$1</b>")
        text = text.replace(/__([^_\n]+)__/g, "<b>$1</b>")
        text = text.replace(/~~([^~\n]+)~~/g, "<s>$1</s>")
        text = text.replace(/(^|[^\*])\*([^*\n]+)\*(?!\*)/g, "$1<i>$2</i>")
        text = text.replace(/(^|[^_])_([^_\n]+)_(?!_)/g, "$1<i>$2</i>")

        // Inline code
        text = text.replace(/`([^`\n]+)`/g, function(match, code) {
            return "<code style='font-family:" + root.uiFontFamily +
                   ";background:" + root.themeSurface +
                   ";padding:1px 6px;border-radius:4px;color:" +
                   root.themePrimary + ";'>" +
                   code + "</code>"
        })

        // Links
        var primaryColor = root.themePrimary
        text = text.replace(/\[([^\]]+)\]\((https?:\/\/[^)\s]+)\)/g, function(match, label, url) {
            var safeUrl = encodeURI(url)
            return "<a href=\"" + safeUrl + "\" style='color:" + primaryColor + ";text-decoration:underline;'>" + label + "</a>"
        })
        text = text.replace(/(^|\s)(https?:\/\/[^\s<]+)(?=\s|$)/g, function(match, prefix, url) {
            var trailing = ""
            while (url.length > 0 && /[.,!?;:)\]}]$/.test(url)) {
                trailing = url.slice(-1) + trailing
                url = url.slice(0, -1)
            }
            var safeUrl = encodeURI(url)
            return prefix + "<a href=\"" + safeUrl + "\" style='color:" + primaryColor + ";text-decoration:underline;'>" + url + "</a>" + trailing
        })

        // HR
        text = text.replace(/^(\*\*\*|---|___)[ \t]*$/gm, "<hr style='border-color:" + root.themeOutline + ";opacity:0.3;margin:10px 0;'>")

        // Lists
        var lines = text.split("\n")
        var result = []
        var inList = false, listType = "ul", listItems = []
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]
            var ulMatch = line.match(/^[ \t]*[-*+][ \t]+(.+)$/)
            var olMatch = line.match(/^[ \t]*(\d+)\.[ \t]+(.+)$/)
            if (ulMatch) {
                if (!inList) { inList = true; listType = "ul"; listItems = [] }
                listItems.push(ulMatch[1])
            } else if (olMatch) {
                if (!inList) { inList = true; listType = "ol"; listItems = [] }
                listItems.push(olMatch[2])
            } else {
                if (inList && listItems.length > 0) {
                    var tag = listType === "ul" ? "ul" : "ol"
                    var html = "<" + tag + " style='margin:6px 0;padding-left:20px;'>"
                    for (var j = 0; j < listItems.length; j++) html += "<li>" + listItems[j] + "</li>"
                    html += "</" + tag + ">"
                    result.push(html)
                    listItems = []; inList = false
                }
                if (line.trim() !== "" || result.length === 0 || result[result.length - 1] !== "") {
                    result.push(line)
                }
            }
        }
        if (inList && listItems.length > 0) {
            var tag = listType === "ul" ? "ul" : "ol"
            var html = "<" + tag + " style='margin:6px 0;padding-left:20px;'>"
            for (var k = 0; k < listItems.length; k++) html += "<li>" + listItems[k] + "</li>"
            html += "</" + tag + ">"
            result.push(html)
        }
        text = result.join("\n")

        // LaTeX
        text = text.replace(/\$\$([\s\S]*?)\$\$/g, function(match, formula) {
            return "<div align='center' style='margin:8px 0;'><font face=\"" + root.uiFontFamily + "\" style='font-size:16px;'>" + root.latexToHtml(formula) + "</font></div>"
        })
        text = text.replace(/\\\[([\s\S]*?)\\\]/g, function(match, formula) {
            return "<div align='center' style='margin:8px 0;'><font face=\"" + root.uiFontFamily + "\" style='font-size:16px;'>" + root.latexToHtml(formula) + "</font></div>"
        })
        text = text.replace(/\\\(([\s\S]*?)\\\)/g, function(match, formula) {
            return "<font face=\"" + root.uiFontFamily + "\" style='font-size:14px;'>" + root.latexToHtml(formula) + "</font>"
        })
        text = text.replace(/\$([^\$\n]+)\$/g, function(match, formula) {
            return "<font face=\"" + root.uiFontFamily + "\" style='font-size:14px;'>" + root.latexToHtml(formula) + "</font>"
        })

        text = text.replace(/\n/g, "<br>")

        for (var ci = 0; ci < codeBlocks.length; ci++) {
            text = text.replace("%%%CODEBLOCK%%%", codeBlocks[ci])
        }

        return text
    }

    function openLink(url) {
        if (!url || url.length === 0) return
        console.log("AI Widget opening URL:", url)
        Qt.openUrlExternally(url)
    }

    // =========================================================
    // CLIPBOARD HELPERS
    // =========================================================

    TextEdit {
        id: clipboardHelper
        visible: false
    }

    Process {
        id: copyProcess
        property string textToCopy: ""
        command: [
            "sh",
            "-c",
            "printf '%s' \"$1\" | wl-copy 2>/dev/null || printf '%s' \"$1\" | xclip -selection clipboard 2>/dev/null",
            "_",
            textToCopy
        ]
    }

    function copyToClipboard(textToCopy) {
        if (!textToCopy || textToCopy.length === 0) return
        try {
            clipboardHelper.text = textToCopy
            clipboardHelper.selectAll()
            clipboardHelper.copy()
            clipboardHelper.text = ""
        } catch (e) {
            console.log("AI Widget QML copy error:", e)
        }
        copyProcess.textToCopy = textToCopy
        copyProcess.running = true
        console.log("AI Widget copied text to clipboard")
    }

    function getCurrentTime() {
        var now = new Date()
        var hours = now.getHours()
        var minutes = now.getMinutes()
        var ampm = hours >= 12 ? "pm" : "am"
        hours = hours % 12
        if (hours === 0) hours = 12
        var hoursStr = (hours < 10 ? "0" : "") + hours
        var minutesStr = (minutes < 10 ? "0" : "") + minutes
        return hoursStr + ":" + minutesStr + " " + ampm
    }

    // =========================================================
    // MODEL LIST
    // =========================================================

    ListModel {
        id: modelList

        ListElement {
            modelId: "gemini-3.6-flash"
            modelName: "Gemini 3.6 Flash"
            description: "Cepat + kuat"
        }
        ListElement {
            modelId: "gemini-3.5-flash"
            modelName: "Gemini 3.5 Flash"
            description: "Coding + reasoning"
        }
        ListElement {
            modelId: "gemini-3.5-flash-lite"
            modelName: "Gemini 3.5 Flash-Lite"
            description: "Cepat + hemat"
        }
        ListElement {
            modelId: "gemini-3.1-flash-lite"
            modelName: "Gemini 3.1 Flash-Lite"
            description: "Ringan"
        }
    }

    // =========================================================
    // THEME LOADING
    // =========================================================

    function loadTheme(data) {
        try {
            const scheme = JSON.parse(data)
            const c = scheme.colours
            root.themeSurface = "#" + c.surface
            root.themeSurfaceContainer = "#" + c.surfaceContainer
            root.themeSurfaceContainerHigh = "#" + c.surfaceContainerHigh
            root.themePrimary = "#" + c.primary
            root.themeOnPrimary = "#" + c.onPrimary
            root.themeOnSurface = "#" + c.onSurface
            root.themeOnSurfaceVariant = "#" + c.onSurfaceVariant
            root.themeOutline = "#" + c.outline
            console.log("AI Widget theme:", scheme.name, scheme.flavour, scheme.mode)
        } catch (e) {
            console.log("AI Widget theme error:", e)
        }
    }

    FileView {
        id: schemeFile
        path: Quickshell.env("HOME") + "/.local/state/caelestia/scheme.json"
        watchChanges: true
        onLoaded: root.loadTheme(text())
        onFileChanged: reload()
    }

    // =========================================================
    // FILE ATTACHMENT PICKER
    // =========================================================

    Process {
        id: imagePickerProcess
        command: [
            "/usr/bin/zenity",
            "--file-selection",
            "--title=Pilih file untuk AI",
            "--file-filter=Semua file | *"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const path = text.trim()
                if (path.length === 0) {
                    console.log("AI Widget: file picker dibatalkan")
                    return
                }
                root.attachedImagePath = path
                root.attachedImageUrl = "file://" + encodeURIComponent(path).replace(/%2F/g, "/")
                root.attachmentPreviewOpen = false
                console.log("AI Widget file attached:", path)
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                const errorText = text.trim()
                if (errorText.length > 0) console.log("AI Widget file picker error:", errorText)
            }
        }
    }

    // =========================================================
    // CHAT DATA
    // =========================================================

    ListModel {
        id: messages
    }

    // =========================================================
    // SESSIONS DATA & MANAGEMENT
    // =========================================================

    ListModel {
        id: sessionsModel
    }

    FileView {
        id: sessionsFileView
        path: Quickshell.env("HOME") + "/.local/share/ai-widget/sessions.json"
        watchChanges: false
        onLoaded: root.loadSessionsFromJSON(text())
    }

    Process {
        id: sessionsWriterProcess
        property string pendingContent: ""
        command: [
            "python3",
            "-c",
            "import sys, pathlib; p=pathlib.Path(sys.argv[2]); p.parent.mkdir(parents=True, exist_ok=True); p.write_text(sys.argv[1], encoding='utf-8')",
            pendingContent,
            Quickshell.env("HOME") + "/.local/share/ai-widget/sessions.json"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                console.log("AI Widget sessions saved to disk")
            }
        }
    }

    function hasSession(sessionId) {
        for (var i = 0; i < sessionsModel.count; i++) {
            if (sessionsModel.get(i).sessionId === sessionId) return true
        }
        return false
    }

    function loadSessionsFromJSON(data) {
        if (!data || data.trim().length === 0) {
            root.createNewSession()
            return
        }
        try {
            var parsed = JSON.parse(data)
            var list = []
            var savedActiveId = ""

            if (Array.isArray(parsed)) {
                list = parsed
            } else if (parsed && typeof parsed === "object") {
                list = parsed.sessions || []
                savedActiveId = parsed.activeSessionId || ""
            }

            if (list.length === 0) {
                root.createNewSession()
                return
            }

            sessionsModel.clear()
            for (var i = 0; i < list.length; i++) {
                var s = list[i]
                sessionsModel.append({
                    sessionId: s.id || ("session_" + i),
                    title: s.title || "Percakapan",
                    timestamp: s.timestamp || "",
                    messagesJson: JSON.stringify(s.messages || [])
                })
            }

            var targetId = savedActiveId
            if (!targetId || !root.hasSession(targetId)) {
                targetId = sessionsModel.get(0).sessionId
            }

            root.loadSession(targetId, false)
        } catch (e) {
            console.log("AI Widget sessions JSON parse error:", e)
            if (sessionsModel.count === 0) {
                root.createNewSession()
            }
        }
    }

    function saveSessionsFile() {
        var list = []
        for (var i = 0; i < sessionsModel.count; i++) {
            var item = sessionsModel.get(i)
            var msgs = []
            try {
                msgs = JSON.parse(item.messagesJson)
            } catch (e) {
                msgs = []
            }
            list.push({
                id: item.sessionId,
                title: item.title,
                timestamp: item.timestamp,
                messages: msgs
            })
        }
        var payload = {
            activeSessionId: root.activeSessionId,
            sessions: list
        }
        sessionsWriterProcess.pendingContent = JSON.stringify(payload, null, 2)
        if (!sessionsWriterProcess.running) {
            sessionsWriterProcess.running = true
        }
    }

    function saveCurrentSession() {
        if (messages.count === 0) return

        var msgsArray = []
        var firstUserMsg = ""

        for (var i = 0; i < messages.count; i++) {
            var msg = messages.get(i)
            if (!msg || msg.content === "Thinking...") continue
            msgsArray.push({
                role: msg.role,
                content: msg.content,
                timestamp: msg.timestamp || "",
                imagePath: msg.imagePath || ""
            })
            if (!firstUserMsg && msg.role === "user" && msg.content) {
                firstUserMsg = msg.content
            }
        }

        if (msgsArray.length === 0) return

        var titleText = "Percakapan Baru"
        if (firstUserMsg) {
            var clean = firstUserMsg.replace(/[\r\n]+/g, " ").trim()
            titleText = clean.length > 30 ? clean.substring(0, 30) + "..." : clean
        }

        var currentTs = root.getCurrentTime()
        var messagesJson = JSON.stringify(msgsArray)

        if (root.activeSessionId === "") {
            root.activeSessionId = "session_" + Date.now()
        }

        var foundIndex = -1
        for (var j = 0; j < sessionsModel.count; j++) {
            if (sessionsModel.get(j).sessionId === root.activeSessionId) {
                foundIndex = j
                break
            }
        }

        if (foundIndex >= 0) {
            sessionsModel.set(foundIndex, {
                sessionId: root.activeSessionId,
                title: titleText,
                timestamp: currentTs,
                messagesJson: messagesJson
            })
        } else {
            sessionsModel.insert(0, {
                sessionId: root.activeSessionId,
                title: titleText,
                timestamp: currentTs,
                messagesJson: messagesJson
            })
        }

        root.saveSessionsFile()
    }

    function createNewSession() {
        root.saveCurrentSession()

        messages.clear()
        messages.append({
            role: "assistant",
            content: "Halo! AI Assistant siap digunakan.",
            timestamp: root.getCurrentTime(),
            imagePath: ""
        })

        root.activeSessionId = "session_" + Date.now()
        root.sidebarOpen = false
        root.scrollToBottom()
    }

    function loadSession(sessionId, saveFirst) {
        if (saveFirst !== false) {
            root.saveCurrentSession()
        }

        var targetIndex = -1
        for (var i = 0; i < sessionsModel.count; i++) {
            if (sessionsModel.get(i).sessionId === sessionId) {
                targetIndex = i
                break
            }
        }

        if (targetIndex < 0) return

        var item = sessionsModel.get(targetIndex)
        var msgs = []
        try {
            msgs = JSON.parse(item.messagesJson)
        } catch (e) {
            msgs = []
        }

        messages.clear()
        for (var j = 0; j < msgs.length; j++) {
            var m = msgs[j]
            messages.append({
                role: m.role,
                content: m.content,
                timestamp: m.timestamp || root.getCurrentTime(),
                imagePath: m.imagePath || ""
            })
        }

        if (messages.count === 0) {
            messages.append({
                role: "assistant",
                content: "Halo! AI Assistant siap digunakan.",
                timestamp: root.getCurrentTime(),
                imagePath: ""
            })
        }

        root.activeSessionId = sessionId
        root.sidebarOpen = false
        root.scrollToBottom()
    }

    function deleteSession(sessionId) {
        var targetIndex = -1
        for (var i = 0; i < sessionsModel.count; i++) {
            if (sessionsModel.get(i).sessionId === sessionId) {
                targetIndex = i
                break
            }
        }

        if (targetIndex < 0) return

        clearHistoryProcess.pendingSessionId = sessionId
        clearHistoryProcess.running = true

        sessionsModel.remove(targetIndex)
        root.saveSessionsFile()

        if (root.activeSessionId === sessionId) {
            if (sessionsModel.count > 0) {
                root.loadSession(sessionsModel.get(0).sessionId, false)
            } else {
                root.createNewSession()
            }
        }
    }

    // =========================================================
    // LOAD SAVED MODEL
    // =========================================================

    Process {
        id: modelLoadProcess
        command: [
            Quickshell.env("HOME") + "/.config/ai-widget/gemini.py",
            "--get-model"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text)
                    if (!result.ok) return
                    const modelId = result.model
                    for (let i = 0; i < modelList.count; i++) {
                        const item = modelList.get(i)
                        if (item.modelId === modelId) {
                            root.selectedModel = item.modelId
                            root.selectedModelName = item.modelName
                            console.log("AI Widget saved model:", modelId)
                            break
                        }
                    }
                } catch (e) {
                    console.log("AI Widget model load error:", e)
                }
            }
        }
    }

    // =========================================================
    // LOAD CHAT HISTORY
    // =========================================================

    Process {
        id: historyLoadProcess
        command: [
            Quickshell.env("HOME") + "/.config/ai-widget/gemini.py",
            "--history"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text)
                    if (!result.ok) return
                    messages.clear()
                    const history = result.history || []
                    for (let i = 0; i < history.length; i++) {
                        const item = history[i]
                        if (!item.parts || item.parts.length === 0) continue
                        let content = ""
                        for (let j = 0; j < item.parts.length; j++) {
                            if (item.parts[j].text) content += item.parts[j].text
                        }
                        const hasImage = item.parts.some(part => part.inline_data)
                        if (!content && hasImage) content = "🖼 Image"
                        if (!content) continue
                        messages.append({
                            role: item.role === "user" ? "user" : "assistant",
                            content: content,
                            timestamp: root.getCurrentTime(),
                            imagePath: ""
                        })
                    }
                    if (messages.count === 0) {
                        messages.append({
                            role: "assistant",
                            content: "Halo! AI Assistant siap digunakan.",
                            timestamp: root.getCurrentTime(),
                            imagePath: ""
                        })
                    }
                    root.scrollToBottom()
                    console.log("AI Widget history loaded:", messages.count, "messages")
                } catch (e) {
                    console.log("AI Widget history error:", e)
                    if (messages.count === 0) {
                        messages.append({
                            role: "assistant",
                            content: "Halo! AI Assistant siap digunakan.",
                            timestamp: root.getCurrentTime(),
                            imagePath: ""
                        })
                    }
                }
            }
        }
    }

    // =========================================================
    // SAVE MODEL
    // =========================================================

    Process {
        id: modelSaveProcess
        property string pendingModel: ""
        command: [
            Quickshell.env("HOME") + "/.config/ai-widget/gemini.py",
            "--set-model",
            pendingModel
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text)
                    if (result.ok) console.log("AI Widget model saved:", result.model)
                } catch (e) {
                    console.log("AI Widget model save error:", e)
                }
            }
        }
    }

    // =========================================================
    // CLEAR HISTORY
    // =========================================================

    Process {
        id: clearHistoryProcess
        property string pendingSessionId: ""
        command: [
            Quickshell.env("HOME") + "/.config/ai-widget/gemini.py",
            "--clear",
            "--session",
            pendingSessionId.length > 0 ? pendingSessionId : root.activeSessionId
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text)
                    if (result.ok) {
                        if (clearHistoryProcess.pendingSessionId === "" || clearHistoryProcess.pendingSessionId === root.activeSessionId) {
                            messages.clear()
                            messages.append({
                                role: "assistant",
                                content: "Chat dibersihkan. Silakan mulai percakapan baru.",
                                timestamp: root.getCurrentTime(),
                                imagePath: ""
                            })
                        }
                        console.log("AI Widget history cleared for session:", clearHistoryProcess.pendingSessionId)
                        clearHistoryProcess.pendingSessionId = ""
                    }
                } catch (e) {
                    console.log("AI Widget clear error:", e)
                    clearHistoryProcess.pendingSessionId = ""
                }
            }
        }
    }

    // =========================================================
    // GEMINI PROCESS
    // =========================================================

    Process {
        id: geminiProcess
        property string pendingMessage: ""
        property string pendingImagePath: ""

        command: pendingImagePath.length > 0
            ? [
                Quickshell.env("HOME") + "/.config/ai-widget/gemini.py",
                root.selectedModel,
                pendingMessage,
                "--session",
                root.activeSessionId,
                "--file",
                pendingImagePath
            ]
            : [
                Quickshell.env("HOME") + "/.config/ai-widget/gemini.py",
                root.selectedModel,
                pendingMessage,
                "--session",
                root.activeSessionId
            ]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text)
                    if (messages.count > 0) {
                        const lastIndex = messages.count - 1
                        const lastMessage = messages.get(lastIndex)
                        if (lastMessage.content === "Thinking...") {
                            messages.set(lastIndex, {
                                role: "assistant",
                                content: result.ok ? result.reply : "Error: " + result.error,
                                timestamp: root.getCurrentTime(),
                                imagePath: ""
                            })
                        }
                    }
                } catch (e) {
                    console.log("AI Widget JSON error:", e, text)
                    if (messages.count > 0) {
                        const lastIndex = messages.count - 1
                        const lastMessage = messages.get(lastIndex)
                        if (lastMessage.content === "Thinking...") {
                            messages.set(lastIndex, {
                                role: "assistant",
                                content: "Response Gemini tidak valid.",
                                timestamp: root.getCurrentTime(),
                                imagePath: ""
                            })
                        }
                    }
                }
                geminiProcess.pendingMessage = ""
                geminiProcess.pendingImagePath = ""
                root.saveCurrentSession()
                root.scrollToBottom()
            }
        }
    }

    // =========================================================
    // SEND MESSAGE (normal)
    // =========================================================

    function sendMessage(message) {
        const cleanMessage = message.trim()
        if (cleanMessage.length === 0 && root.attachedImagePath.length === 0) return
        if (geminiProcess.running) return
        if (clearHistoryProcess.running) return

        const imagePath = root.attachedImagePath
        const attachmentIsImage = root.isImageFile(imagePath)

        messages.append({
            role: "user",
            content: cleanMessage.length > 0
                ? cleanMessage
                : (attachmentIsImage ? "🖼 Image" : "📎 " + root.fileName(imagePath)),
            timestamp: root.getCurrentTime(),
            imagePath: imagePath
        })

        input.text = ""
        root.attachedImagePath = ""
        root.attachedImageUrl = ""
        root.attachmentPreviewOpen = false

        messages.append({
            role: "assistant",
            content: "Thinking...",
            timestamp: root.getCurrentTime(),
            imagePath: ""
        })

        geminiProcess.pendingMessage = cleanMessage
        geminiProcess.pendingImagePath = imagePath
        geminiProcess.running = true

        root.saveCurrentSession()
        root.scrollToBottom()
    }

    // =========================================================
    // REWRITE / EDIT
    // =========================================================

    function rewriteMessage(index, newText) {
        if (geminiProcess.running || clearHistoryProcess.running) return
        var text = newText.trim()
        if (text.length === 0) return

        // Update konten pesan user
        var oldMsg = messages.get(index)
        messages.set(index, {
            role: "user",
            content: text,
            timestamp: root.getCurrentTime(),
            imagePath: oldMsg.imagePath
        })

        // Hapus semua pesan setelahnya
        while (messages.count > index + 1) {
            messages.remove(index + 1)
        }

        // Kirim ulang ke AI
        messages.append({
            role: "assistant",
            content: "Thinking...",
            timestamp: root.getCurrentTime(),
            imagePath: ""
        })

        geminiProcess.pendingMessage = text
        geminiProcess.pendingImagePath = ""
        geminiProcess.running = true

        root.scrollToBottom()
    }

    // =========================================================
    // REFRESH AI RESPONSE
    // =========================================================

    function refreshMessage(index) {
        if (geminiProcess.running || clearHistoryProcess.running) return
        var userMsg = messages.get(index)
        if (!userMsg || userMsg.role !== "user") return

        // Hapus semua pesan setelah pesan user ini
        while (messages.count > index + 1) {
            messages.remove(index + 1)
        }

        // Tambahkan respon AI baru ("Thinking...")
        messages.append({
            role: "assistant",
            content: "Thinking...",
            timestamp: root.getCurrentTime(),
            imagePath: ""
        })

        geminiProcess.pendingMessage = userMsg.content
        geminiProcess.pendingImagePath = userMsg.imagePath || ""
        geminiProcess.running = true

        root.scrollToBottom()
    }

    // =========================================================
    // SELECT MODEL
    // =========================================================

    function selectModel(modelId, modelName) {
        if (geminiProcess.running) return
        root.selectedModel = modelId
        root.selectedModelName = modelName
        root.modelMenuOpen = false
        modelSaveProcess.pendingModel = modelId
        modelSaveProcess.running = true
        console.log("AI Widget model:", modelId)
    }

    // =========================================================
    // CLEAR CHAT
    // =========================================================

    function clearChat() {
        if (geminiProcess.running) return
        if (clearHistoryProcess.running) return
        clearHistoryProcess.running = true
    }

    // =========================================================
    // EXPORT TO MARKDOWN
    // =========================================================

    property string exportPendingContent: ""

    Process {
        id: markdownSaveDialogProcess
        command: [
            "/usr/bin/zenity",
            "--file-selection",
            "--save",
            "--confirm-overwrite",
            "--filename=chat-export.md",
            "--title=Export Chat ke Markdown (.md)",
            "--file-filter=File Markdown (*.md) | *.md",
            "--file-filter=Semua file | *"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var path = text.trim()
                if (path.length === 0) {
                    console.log("AI Widget export dibatalkan oleh pengguna")
                    return
                }
                if (!path.toLowerCase().endsWith(".md")) {
                    path += ".md"
                }
                root.saveMarkdownToFile(path)
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                const err = text.trim()
                if (err.length > 0) console.log("AI Widget export dialog error:", err)
            }
        }
    }

    Process {
        id: markdownWriterProcess
        property string pendingPath: ""
        property string pendingContent: ""
        command: [
            "python3",
            "-c",
            "import sys, pathlib; pathlib.Path(sys.argv[2]).write_text(sys.argv[1], encoding='utf-8')",
            pendingContent,
            pendingPath
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                console.log("AI Widget percakapan berhasil diekspor ke:", markdownWriterProcess.pendingPath)
            }
        }
    }

    function exportToMarkdown() {
        if (messages.count === 0) return

        var mdText = ""
        for (var i = 0; i < messages.count; i++) {
            var item = messages.get(i)
            if (!item || item.content === "Thinking...") continue

            var roleTitle = item.role === "user" ? "User" : "AI"
            var timestamp = (item.timestamp !== undefined && item.timestamp !== "") ? (" (" + item.timestamp + ")") : ""

            mdText += "# [" + roleTitle + "]" + timestamp + "\n\n"
            mdText += item.content + "\n\n"
            if (i < messages.count - 1) {
                mdText += "---\n\n"
            }
        }

        if (mdText.trim().length === 0) return

        root.exportPendingContent = mdText
        if (!markdownSaveDialogProcess.running) {
            markdownSaveDialogProcess.running = true
        }
    }

    function saveMarkdownToFile(filePath) {
        markdownWriterProcess.pendingPath = filePath
        markdownWriterProcess.pendingContent = root.exportPendingContent
        markdownWriterProcess.running = true
    }

    // =========================================================
    // REMOVE ATTACHMENT
    // =========================================================

    function removeImage() {
        root.attachedImagePath = ""
        root.attachedImageUrl = ""
        root.attachmentPreviewOpen = false
    }

    // =========================================================
    // SCROLL
    // =========================================================

    function scrollToBottom() {
        Qt.callLater(function() {
            chatView.contentY = Math.max(0, chatView.contentHeight - chatView.height)
        })
    }

    // =========================================================
    // STARTUP
    // =========================================================

    Component.onCompleted: {
        modelLoadProcess.running = true
    }

    // =========================================================
    // MAIN WINDOW
    // =========================================================

    FloatingWindow {
        id: panel
        title: "AI Assistant"
        implicitWidth: 430
        implicitHeight: 760
        minimumSize: Qt.size(360, 500)
        maximumSize: Qt.size(900, 1200)
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(root.themeSurface.r, root.themeSurface.g, root.themeSurface.b, root.windowTransparency)
            radius: 20
            border.width: 1
            border.color: root.themeOutline

            // Overlay Backdrop saat Sidebar Terbuka
            Rectangle {
                visible: root.sidebarOpen
                anchors.fill: parent
                color: "#80000000"
                radius: 20
                z: 850
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.sidebarOpen = false
                }
            }

            // SIDEBAR DRAWER (RIWAYAT CHAT & SESI BARU)
            Rectangle {
                id: sidebarDrawer
                z: 900
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: root.sidebarOpen ? Math.min(parent.width * 0.8, 310) : 0
                visible: width > 0
                color: root.themeSurfaceContainerHigh
                radius: 20
                border.width: 1
                border.color: root.themeOutline
                clip: true

                Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.InOutQuad } }

                Column {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    // Header Sidebar
                    Row {
                        width: parent.width
                        height: 36
                        spacing: 8

                        Text {
                            text: "Riwayat Chat"
                            color: root.themeOnSurface
                            font.family: root.uiFontFamily
                            font.pixelSize: 15
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item { width: parent.width - 200; height: 1 }

                        // Tombol Sesi Baru (+)
                        Rectangle {
                            width: 28
                            height: 28
                            radius: 8
                            color: newChatSideMouse.containsMouse ? root.themePrimary : root.themeSurfaceContainer
                            border.width: 1
                            border.color: root.themeOutline
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                color: newChatSideMouse.containsMouse ? root.themeOnPrimary : root.themeOnSurface
                                font.family: root.uiFontFamily
                                font.pixelSize: 18
                                font.bold: true
                            }

                            MouseArea {
                                id: newChatSideMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.createNewSession()
                            }
                        }

                        // Tombol Tutup Sidebar (×)
                        Text {
                            text: "×"
                            color: closeSideMouse.containsMouse ? root.themePrimary : root.themeOnSurfaceVariant
                            font.family: root.uiFontFamily
                            font.pixelSize: 22
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                id: closeSideMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.sidebarOpen = false
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: root.themeOutline
                        opacity: 0.35
                    }

                    // List Sesi Chat
                    Flickable {
                        width: parent.width
                        height: parent.height - 60
                        contentWidth: width
                        contentHeight: sessionsColumn.height
                        clip: true

                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 4 }

                        Column {
                            id: sessionsColumn
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: sessionsModel

                                delegate: Rectangle {
                                    width: sessionsColumn.width
                                    height: 52
                                    radius: 10
                                    color: model.sessionId === root.activeSessionId
                                        ? Qt.rgba(root.themePrimary.r, root.themePrimary.g, root.themePrimary.b, 0.2)
                                        : (sessionMouse.containsMouse ? root.themeSurfaceContainer : "transparent")
                                    border.width: model.sessionId === root.activeSessionId ? 1 : 0
                                    border.color: root.themePrimary

                                    MouseArea {
                                        id: sessionMouse
                                        anchors.fill: parent
                                        anchors.rightMargin: 32
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.loadSession(model.sessionId)
                                    }

                                    Column {
                                        anchors.left: parent.left
                                        anchors.right: deleteSessionBtn.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 6
                                        spacing: 2

                                        Text {
                                            width: parent.width
                                            text: model.title
                                            color: model.sessionId === root.activeSessionId ? root.themePrimary : root.themeOnSurface
                                            font.family: root.uiFontFamily
                                            font.pixelSize: 12
                                            font.bold: model.sessionId === root.activeSessionId
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            text: model.timestamp
                                            color: root.themeOnSurfaceVariant
                                            font.family: root.uiFontFamily
                                            font.pixelSize: 10
                                            opacity: 0.7
                                        }
                                    }

                                    // Tombol Hapus Sesi (🗑)
                                    Item {
                                        id: deleteSessionBtn
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.rightMargin: 8
                                        width: 22
                                        height: 22

                                        Text {
                                            anchors.centerIn: parent
                                            text: "🗑"
                                            font.family: root.uiFontFamily
                                            font.pixelSize: 13
                                            color: deleteMouse.containsMouse ? "#ff6b6b" : root.themeOnSurfaceVariant
                                            opacity: deleteMouse.containsMouse ? 1.0 : 0.6
                                        }

                                        MouseArea {
                                            id: deleteMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.deleteSession(model.sessionId)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Column {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                // HEADER
                Item {
                    width: parent.width
                    height: 42

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        // Tombol Menu ☰ (buka sidebar riwayat chat)
                        Text {
                            text: "☰"
                            color: sideToggleMouse.containsMouse ? root.themePrimary : root.themeOnSurface
                            font.family: root.uiFontFamily
                            font.pixelSize: 18
                            anchors.verticalCenter: parent.verticalCenter

                            MouseArea {
                                id: sideToggleMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.sidebarOpen = !root.sidebarOpen
                            }
                        }

                        Text {
                            text: "✦"
                            color: root.themePrimary
                            font.family: root.uiFontFamily
                            font.pixelSize: 20
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "AI Assistant"
                            color: root.themeOnSurface
                            font.family: root.uiFontFamily
                            font.pixelSize: 16
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        // Tombol Sesi Baru +
                        Rectangle {
                            height: 28
                            width: 28
                            radius: 8
                            color: newChatHeaderMouse.containsMouse ? root.themePrimary : root.themeSurfaceContainer
                            border.width: 1
                            border.color: newChatHeaderMouse.containsMouse ? root.themePrimary : root.themeOutline
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                color: newChatHeaderMouse.containsMouse ? root.themeOnPrimary : root.themeOnSurface
                                font.family: root.uiFontFamily
                                font.pixelSize: 17
                                font.bold: true
                            }

                            MouseArea {
                                id: newChatHeaderMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.createNewSession()
                            }
                        }

                        // Tombol Export .md
                        Rectangle {
                            height: 28
                            width: exportText.implicitWidth + 14
                            radius: 8
                            color: exportMouse.containsMouse ? root.themeSurfaceContainerHigh : root.themeSurfaceContainer
                            border.width: 1
                            border.color: exportMouse.containsMouse ? root.themePrimary : root.themeOutline
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                id: exportText
                                anchors.centerIn: parent
                                text: "🗁 Export .md"
                                color: exportMouse.containsMouse ? root.themePrimary : root.themeOnSurface
                                font.family: root.uiFontFamily
                                font.pixelSize: 11
                                font.bold: true
                            }

                            MouseArea {
                                id: exportMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.exportToMarkdown()
                            }
                        }

                        // Tombol Clear Chat
                        Text {
                            text: "↺"
                            color: clearMouse.containsMouse ? root.themePrimary : root.themeOnSurfaceVariant
                            font.family: root.uiFontFamily
                            font.pixelSize: 20
                            anchors.verticalCenter: parent.verticalCenter
                            MouseArea {
                                id: clearMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.clearChat()
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: root.themeOutline
                    opacity: 0.35
                }

                // MODEL SELECTOR
                Rectangle {
                    id: modelSelector
                    width: parent.width
                    height: 44
                    color: root.themeSurfaceContainer
                    radius: 12
                    border.width: 1
                    border.color: root.themeOutline
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.modelMenuOpen = !root.modelMenuOpen
                    }
                    Row {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 14
                        anchors.rightMargin: 12
                        spacing: 8
                        Text {
                            text: "AI"
                            color: root.themePrimary
                            font.family: root.uiFontFamily
                            font.pixelSize: 12
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: root.selectedModelName
                            color: root.themeOnSurface
                            font.family: root.uiFontFamily
                            font.pixelSize: 13
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Item { width: parent.width - 240; height: 1 }
                        Text {
                            text: root.modelMenuOpen ? "▲" : "▼"
                            color: root.themeOnSurfaceVariant
                            font.family: root.uiFontFamily
                            font.pixelSize: 10
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                // MODEL MENU
                Rectangle {
                    id: modelMenu
                    width: parent.width
                    height: root.modelMenuOpen ? 4 * 52 + 8 : 0
                    visible: root.modelMenuOpen
                    color: root.themeSurfaceContainerHigh
                    radius: 12
                    clip: true
                    Column {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 2
                        Repeater {
                            model: modelList
                            delegate: Rectangle {
                                width: modelMenu.width - 8
                                height: 50
                                radius: 9
                                color: model.modelId === root.selectedModel ? root.themePrimary : "transparent"
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.selectModel(model.modelId, model.modelName)
                                }
                                Column {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.leftMargin: 12
                                    spacing: 2
                                    Text {
                                        text: model.modelName
                                        color: model.modelId === root.selectedModel ? root.themeOnPrimary : root.themeOnSurface
                                        font.family: root.uiFontFamily
                                        font.pixelSize: 13
                                        font.bold: true
                                    }
                                    Text {
                                        text: model.description
                                        color: model.modelId === root.selectedModel ? root.themeOnPrimary : root.themeOnSurfaceVariant
                                        opacity: 0.8
                                        font.family: root.uiFontFamily
                                        font.pixelSize: 10
                                    }
                                }
                            }
                        }
                    }
                }

                // CHAT
                Flickable {
                    id: chatView
                    width: parent.width
                    height: parent.height - 135 - (root.modelMenuOpen ? 216 : 0) - inputArea.height
                    contentWidth: width
                    contentHeight: chatColumn.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        id: chatScrollBar
                        policy: ScrollBar.AsNeeded
                        width: 6
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.NoButton
                        propagateComposedEvents: true
                        onWheel: function(wheel) {
                            var move = (wheel.angleDelta.y !== 0 ? (wheel.angleDelta.y / 120.0) * 85.0 : wheel.pixelDelta.y * 2.0)
                            chatView.contentY = Math.max(0, Math.min(chatView.contentHeight - chatView.height, chatView.contentY - move))
                        }
                    }

                    Column {
                        id: chatColumn
                        width: chatView.width
                        spacing: 12

                        Repeater {
                            model: messages

                            delegate: Column {
                                id: delegateRoot
                                width: chatColumn.width
                                spacing: 5

                                property bool editing: false
                                property string editText: model.content

                                Text {
                                    text: model.role === "user" ? "You" : "AI"
                                    color: model.role === "user" ? root.themePrimary : root.themeOnSurfaceVariant
                                    font.family: root.uiFontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                Rectangle {
                                    width: parent.width
                                    height: messageColumn.height + 20
                                    color: model.role === "user"
                                        ? Qt.rgba(root.themePrimary.r, root.themePrimary.g, root.themePrimary.b, 0.15)
                                        : root.themeSurfaceContainer
                                    radius: 14

                                    Column {
                                        id: messageColumn
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.topMargin: 10
                                        anchors.leftMargin: 14
                                        anchors.rightMargin: 14
                                        spacing: 8

                                        // Mode Edit
                                        Column {
                                            visible: editing
                                            width: parent.width
                                            spacing: 8

                                            ScrollView {
                                                id: editScroll
                                                width: parent.width
                                                height: Math.min(200, Math.max(60, editArea.contentHeight + 20))
                                                clip: true
                                                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                                TextArea {
                                                    id: editArea
                                                    width: editScroll.width - 10
                                                    text: editText
                                                    wrapMode: TextArea.Wrap
                                                    font.family: root.uiFontFamily
                                                    font.pixelSize: 14
                                                    color: root.themeOnSurface
                                                    selectionColor: root.themePrimary
                                                    selectedTextColor: root.themeOnPrimary
                                                    background: Rectangle {
                                                        color: root.themeSurface
                                                        radius: 6
                                                        border.color: root.themeOutline
                                                    }
                                                    onTextChanged: editText = text
                                                }
                                            }

                                            Row {
                                                spacing: 8
                                                Button {
                                                    text: "Save"
                                                    onClicked: {
                                                        var newText = editText.trim()
                                                        if (newText.length === 0) {
                                                            editing = false
                                                            return
                                                        }
                                                        root.rewriteMessage(index, newText)
                                                        editing = false
                                                    }
                                                }
                                                Button {
                                                    text: "Cancel"
                                                    onClicked: {
                                                        editing = false
                                                    }
                                                }
                                            }
                                        }

                                        // Attachment (gambar/file)
                                        Image {
                                            visible: !editing && model.imagePath !== "" && root.isImageFile(model.imagePath)
                                            source: visible ? "file://" + encodeURIComponent(model.imagePath).replace(/%2F/g, "/") : ""
                                            width: visible ? Math.min(parent.width, 220) : 0
                                            height: visible ? 150 : 0
                                            fillMode: Image.PreserveAspectCrop
                                            clip: true
                                            asynchronous: true
                                            sourceSize.width: 500
                                            sourceSize.height: 500
                                            Rectangle {
                                                anchors.fill: parent
                                                color: "transparent"
                                                border.width: 1
                                                border.color: root.themeOutline
                                                radius: 10
                                            }
                                        }

                                        Rectangle {
                                            visible: !editing && model.imagePath !== "" && !root.isImageFile(model.imagePath)
                                            width: visible ? Math.min(parent.width, 330) : 0
                                            height: visible ? 62 : 0
                                            radius: 12
                                            color: model.role === "user" ? root.themeOnSurface : root.themeSurface
                                            border.width: 1
                                            border.color: root.themeOutline
                                            Row {
                                                anchors.fill: parent
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 12
                                                spacing: 10
                                                Text {
                                                    text: root.fileIcon(model.imagePath)
                                                    font.family: root.uiFontFamily
                                                    font.pixelSize: 25
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }
                                                Column {
                                                    width: parent.width - 75
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    spacing: 2
                                                    Text {
                                                        width: parent.width
                                                        text: root.fileName(model.imagePath)
                                                        color: model.role === "user" ? root.themeOnSurface : root.themeOnSurface
                                                        font.family: root.uiFontFamily
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                        elide: Text.ElideMiddle
                                                    }
                                                    Text {
                                                        text: root.fileExtension(model.imagePath)
                                                        color: model.role === "user" ? root.themeOnSurfaceVariant : root.themeOnSurfaceVariant
                                                        opacity: 0.75
                                                        font.family: root.uiFontFamily
                                                        font.pixelSize: 10
                                                    }
                                                }
                                            }
                                        }

                                        // Teks pesan (Dapat di-highlight dengan mouse & di-copy via Ctrl+C / Klik Kanan)
                                        TextEdit {
                                            id: messageText
                                            visible: !editing
                                            width: parent.width
                                            text: root.markdownToHtml(model.content)
                                            color: root.themeOnSurface
                                            selectionColor: root.themePrimary
                                            selectedTextColor: root.themeOnPrimary
                                            font.family: root.uiFontFamily
                                            font.pixelSize: 14
                                            wrapMode: TextEdit.Wrap
                                            textFormat: TextEdit.RichText
                                            readOnly: true
                                            selectByMouse: true
                                            persistentSelection: true
                                            activeFocusOnPress: true
                                            cursorVisible: false
                                            onLinkActivated: function(link) {
                                                root.openLink(link)
                                            }

                                            // Area Klik Kanan untuk Context Menu (Copy Selection / Copy All)
                                            MouseArea {
                                                anchors.fill: parent
                                                acceptedButtons: Qt.RightButton
                                                cursorShape: messageText.selectedText.length > 0 ? Qt.IBeamCursor : Qt.ArrowCursor
                                                onClicked: function(mouse) {
                                                    if (mouse.button === Qt.RightButton) {
                                                        msgContextMenu.popup()
                                                    }
                                                }
                                            }

                                            Menu {
                                                id: msgContextMenu
                                                background: Rectangle {
                                                    implicitWidth: 170
                                                    color: root.themeSurfaceContainerHigh
                                                    radius: 8
                                                    border.width: 1
                                                    border.color: root.themeOutline
                                                }

                                                MenuItem {
                                                    visible: messageText.selectedText.length > 0
                                                    text: "📋 Salin Pilihan"
                                                    font.family: root.uiFontFamily
                                                    font.pixelSize: 12
                                                    contentItem: Text {
                                                        text: parent.text
                                                        font: parent.font
                                                        color: root.themeOnSurface
                                                        horizontalAlignment: Text.AlignLeft
                                                        verticalAlignment: Text.AlignVCenter
                                                    }
                                                    onTriggered: {
                                                        if (messageText.selectedText.length > 0) {
                                                            root.copyToClipboard(messageText.selectedText)
                                                        }
                                                    }
                                                }

                                                MenuItem {
                                                    text: "🗐 Salin Semua Pesan"
                                                    font.family: root.uiFontFamily
                                                    font.pixelSize: 12
                                                    contentItem: Text {
                                                        text: parent.text
                                                        font: parent.font
                                                        color: root.themeOnSurface
                                                        horizontalAlignment: Text.AlignLeft
                                                        verticalAlignment: Text.AlignVCenter
                                                    }
                                                    onTriggered: {
                                                        root.copyToClipboard(model.content)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // =================================================
                                // BARIS TOMBOL AKSI & TIMESTAMP - DILUAR BUBBLE, KANAN BAWAH BUBBLE
                                // =================================================
                                Row {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 4
                                    spacing: 8
                                    visible: !editing && model.content !== "Thinking..."

                                    // Timestamp waktu (misal: 04:44 am) di kanan bawah bubble pesan
                                    Text {
                                        id: timeStamp
                                        text: (model.timestamp !== undefined && model.timestamp !== "") ? model.timestamp : root.getCurrentTime()
                                        font.family: root.uiFontFamily
                                        font.pixelSize: 10
                                        color: root.themeOnSurfaceVariant
                                        opacity: 0.65
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    // Tombol Edit (Pensil) - khusus pesan user
                                    Item {
                                        id: editButton
                                        visible: model.role === "user"
                                        width: pencilText.implicitWidth + 4
                                        height: 20

                                        Text {
                                            id: pencilText
                                            anchors.centerIn: parent
                                            text: "✎"
                                            font.family: root.uiFontFamily
                                            font.pixelSize: 14
                                            color: editMouse.containsMouse ? root.themePrimary : root.themeOnSurfaceVariant
                                            opacity: editMouse.containsMouse ? 1.0 : 0.7
                                        }

                                        MouseArea {
                                            id: editMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (geminiProcess.running || clearHistoryProcess.running) return
                                                editing = true
                                                editText = model.content
                                                Qt.callLater(function() {
                                                    if (editArea) editArea.forceActiveFocus()
                                                })
                                            }
                                        }
                                    }

                                    // Tombol Refresh (⟳) - khusus pesan user
                                    Item {
                                        id: refreshButton
                                        visible: model.role === "user"
                                        width: refreshText.implicitWidth + 4
                                        height: 20

                                        Text {
                                            id: refreshText
                                            anchors.centerIn: parent
                                            text: "⟳"
                                            font.family: root.uiFontFamily
                                            font.pixelSize: 14
                                            color: refreshMouse.containsMouse ? root.themePrimary : root.themeOnSurfaceVariant
                                            opacity: refreshMouse.containsMouse ? 1.0 : 0.7
                                        }

                                        MouseArea {
                                            id: refreshMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                root.refreshMessage(index)
                                            }
                                        }
                                    }

                                    // Tombol Copy (🗐) - untuk setiap bubble pesan
                                    Item {
                                        id: copyButton
                                        width: copyRow.implicitWidth + 4
                                        height: 20
                                        property bool isCopied: false

                                        Timer {
                                            id: copyResetTimer
                                            interval: 1500
                                            onTriggered: copyButton.isCopied = false
                                        }

                                        Row {
                                            id: copyRow
                                            anchors.centerIn: parent
                                            spacing: 4

                                            Text {
                                                id: copyIcon
                                                text: "🗐"
                                                font.family: root.uiFontFamily
                                                font.pixelSize: 14
                                                color: copyButton.isCopied ? root.themePrimary : (copyMouse.containsMouse ? root.themeOnSurface : root.themeOnSurfaceVariant)
                                                opacity: (copyButton.isCopied || copyMouse.containsMouse) ? 1.0 : 0.7
                                            }

                                            Text {
                                                visible: copyButton.isCopied
                                                text: "Tersalin!"
                                                font.family: root.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                                color: root.themePrimary
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }

                                        MouseArea {
                                            id: copyMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                root.copyToClipboard(model.content)
                                                copyButton.isCopied = true
                                                copyResetTimer.restart()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // INPUT AREA
                Rectangle {
                    id: inputArea
                    width: parent.width
                    height: root.attachedImagePath.length > 0 ? 148 : Math.min(136, Math.max(64, input.contentHeight + 28))
                    color: root.themeSurfaceContainer
                    radius: 17
                    border.width: 1
                    border.color: input.activeFocus ? root.themePrimary : root.themeOutline
                    Behavior on height { NumberAnimation { duration: 120 } }

                    // Attachment preview
                    Rectangle {
                        id: attachmentPreviewBox
                        visible: root.attachedImagePath.length > 0
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.leftMargin: 10
                        anchors.topMargin: 10
                        width: root.isImageFile(root.attachedImagePath) ? 92 : 250
                        height: 72
                        radius: 10
                        color: root.themeSurface
                        border.width: 1
                        border.color: root.themeOutline
                        clip: true
                        MouseArea {
                            anchors.fill: parent
                            anchors.rightMargin: 26
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.attachmentPreviewOpen = true
                        }
                        Image {
                            visible: root.isImageFile(root.attachedImagePath)
                            anchors.fill: parent
                            anchors.margins: 2
                            source: visible ? root.attachedImageUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 300
                            sourceSize.height: 300
                        }
                        Row {
                            visible: !root.isImageFile(root.attachedImagePath)
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 10
                            anchors.rightMargin: 32
                            spacing: 8
                            Text {
                                text: root.fileIcon(root.attachedImagePath)
                                font.family: root.uiFontFamily
                                font.pixelSize: 24
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Column {
                                width: parent.width - 38
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Text {
                                    width: parent.width
                                    text: root.fileName(root.attachedImagePath)
                                    color: root.themeOnSurface
                                    font.family: root.uiFontFamily
                                    font.pixelSize: 11
                                    font.bold: true
                                    elide: Text.ElideMiddle
                                }
                                Text {
                                    text: root.fileExtension(root.attachedImagePath)
                                    color: root.themeOnSurfaceVariant
                                    font.family: root.uiFontFamily
                                    font.pixelSize: 9
                                }
                            }
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.rightMargin: 4
                            anchors.topMargin: 4
                            width: 22
                            height: 22
                            radius: 11
                            color: root.themeSurface
                            border.width: 1
                            border.color: root.themeOutline
                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                color: root.themeOnSurface
                                font.family: root.uiFontFamily
                                font.pixelSize: 15
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.removeImage()
                            }
                        }
                    }

                    // Text input dengan ScrollView + ScrollBar
                    ScrollView {
                        id: inputScroll
                        anchors.left: parent.left
                        anchors.right: attachButton.left
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 14
                        anchors.rightMargin: 6
                        anchors.bottomMargin: 8
                        height: root.attachedImagePath.length > 0 ? 56 : Math.min(108, Math.max(38, input.contentHeight + 12))
                        clip: true

                        ScrollBar.vertical: ScrollBar {
                            id: inputScrollBar
                            policy: ScrollBar.AsNeeded
                            width: 5
                        }

                        TextArea {
                            id: input
                            focus: true
                            width: inputScroll.width - (inputScrollBar.visible ? 8 : 0)
                            color: root.themeOnSurface
                            selectionColor: root.themePrimary
                            selectedTextColor: root.themeOnPrimary
                            font.family: root.uiFontFamily
                            font.pixelSize: 14
                            wrapMode: TextEdit.Wrap
                            selectByMouse: true
                            persistentSelection: true
                            background: null
                            placeholderText: root.attachedImagePath.length > 0 ? "Tambahkan pesan..." : "Message the model..."
                            placeholderTextColor: root.themeOnSurfaceVariant
                            leftPadding: 2
                            rightPadding: 4
                            topPadding: 4
                            bottomPadding: 4
                            Keys.onPressed: function(event) {
                                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    if (event.modifiers & Qt.ShiftModifier) {
                                        event.accepted = false
                                        return
                                    }
                                    root.sendMessage(text)
                                    event.accepted = true
                                }
                            }
                        }
                    }

                    // Attach button
                    Rectangle {
                        id: attachButton
                        anchors.right: sendButton.left
                        anchors.rightMargin: 5
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 8
                        width: 38
                        height: 38
                        radius: 12
                        color: attachMouse.containsMouse ? root.themeSurfaceContainerHigh : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "📎"
                            font.family: root.uiFontFamily
                            font.pixelSize: 18
                            color: root.themeOnSurfaceVariant
                        }
                        MouseArea {
                            id: attachMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!imagePickerProcess.running) {
                                    imagePickerProcess.running = true
                                }
                            }
                        }
                    }

                    // Send button
                    Rectangle {
                        id: sendButton
                        anchors.right: parent.right
                        anchors.rightMargin: 9
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 8
                        width: 40
                        height: 40
                        radius: 13
                        color: (input.text.trim().length > 0 || root.attachedImagePath.length > 0)
                            ? root.themePrimary : root.themeSurfaceContainerHigh
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Text {
                            anchors.centerIn: parent
                            text: "↑"
                            color: (input.text.trim().length > 0 || root.attachedImagePath.length > 0)
                                ? root.themeOnPrimary : root.themeOnSurfaceVariant
                            font.family: root.uiFontFamily
                            font.pixelSize: 21
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.sendMessage(input.text)
                        }
                    }
                }
            }
        }

        // FULL ATTACHMENT PREVIEW
        Rectangle {
            visible: root.attachmentPreviewOpen
            anchors.fill: parent
            color: "#CC000000"
            z: 1000
            MouseArea {
                anchors.fill: parent
                onClicked: root.attachmentPreviewOpen = false
            }
            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width - 40, 700)
                height: Math.min(parent.height - 40, 600)
                radius: 18
                color: root.themeSurfaceContainer
                border.width: 1
                border.color: root.themeOutline
                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse.accepted = true
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.rightMargin: 12
                    anchors.topMargin: 12
                    width: 36
                    height: 36
                    radius: 18
                    color: root.themeSurfaceContainerHigh
                    border.width: 1
                    border.color: root.themeOutline
                    z: 10
                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: root.themeOnSurface
                        font.family: root.uiFontFamily
                        font.pixelSize: 23
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.attachmentPreviewOpen = false
                    }
                }

                Item {
                    id: zoomArea
                    visible: root.isImageFile(root.attachedImagePath)
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 24
                    anchors.rightMargin: 24
                    anchors.topMargin: 55
                    anchors.bottomMargin: 24
                    clip: true
                    property real zoomLevel: 1.0
                    property real imageX: 0
                    property real imageY: 0
                    property real dragStartX: 0
                    property real dragStartY: 0
                    property real startImageX: 0
                    property real startImageY: 0

                    function clampImagePosition() {
                        const maxX = Math.max(0, (zoomImage.width - zoomArea.width) / 2)
                        const maxY = Math.max(0, (zoomImage.height - zoomArea.height) / 2)
                        zoomArea.imageX = Math.max(-maxX, Math.min(maxX, zoomArea.imageX))
                        zoomArea.imageY = Math.max(-maxY, Math.min(maxY, zoomArea.imageY))
                    }

                    Image {
                        id: zoomImage
                        x: (zoomArea.width - width) / 2 + zoomArea.imageX
                        y: (zoomArea.height - height) / 2 + zoomArea.imageY
                        source: root.attachedImageUrl
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        sourceSize.width: 1400
                        sourceSize.height: 1200
                        width: Math.min(zoomArea.width, 1400) * zoomArea.zoomLevel
                        height: Math.min(zoomArea.height, 1200) * zoomArea.zoomLevel
                        Behavior on width { NumberAnimation { duration: 100 } }
                        Behavior on height { NumberAnimation { duration: 100 } }
                        Behavior on x { NumberAnimation { duration: 80 } }
                        Behavior on y { NumberAnimation { duration: 80 } }
                    }

                    MouseArea {
                        id: imageMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        property bool dragging: false
                        onPressed: function(mouse) {
                            dragging = true
                            zoomArea.dragStartX = mouse.x
                            zoomArea.dragStartY = mouse.y
                            zoomArea.startImageX = zoomArea.imageX
                            zoomArea.startImageY = zoomArea.imageY
                        }
                        onPositionChanged: function(mouse) {
                            if (!dragging) return
                            zoomArea.imageX = zoomArea.startImageX + (mouse.x - zoomArea.dragStartX)
                            zoomArea.imageY = zoomArea.startImageY + (mouse.y - zoomArea.dragStartY)
                            zoomArea.clampImagePosition()
                        }
                        onReleased: { dragging = false; zoomArea.clampImagePosition() }
                        onCanceled: { dragging = false; zoomArea.clampImagePosition() }
                        onWheel: function(wheel) {
                            if (wheel.angleDelta.y > 0) {
                                zoomArea.zoomLevel = Math.min(5.0, zoomArea.zoomLevel + 0.15)
                            } else if (wheel.angleDelta.y < 0) {
                                zoomArea.zoomLevel = Math.max(0.25, zoomArea.zoomLevel - 0.15)
                            }
                            if (zoomArea.zoomLevel <= 1.0) {
                                zoomArea.zoomLevel = 1.0
                                zoomArea.imageX = 0
                                zoomArea.imageY = 0
                            }
                            zoomArea.clampImagePosition()
                        }
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 8
                        width: 52
                        height: 24
                        radius: 12
                        color: root.themeSurface
                        opacity: 0.8
                        Text {
                            anchors.centerIn: parent
                            text: Math.round(zoomArea.zoomLevel * 100) + "%"
                            color: root.themeOnSurface
                            font.family: root.uiFontFamily
                            font.pixelSize: 11
                        }
                    }
                }

                Column {
                    visible: !root.isImageFile(root.attachedImagePath)
                    anchors.centerIn: parent
                    width: parent.width - 60
                    spacing: 18
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.fileIcon(root.attachedImagePath)
                        font.family: root.uiFontFamily
                        font.pixelSize: 72
                    }
                    Text {
                        width: parent.width
                        text: root.fileName(root.attachedImagePath)
                        color: root.themeOnSurface
                        font.family: root.uiFontFamily
                        font.pixelSize: 18
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        elide: Text.ElideMiddle
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.fileExtension(root.attachedImagePath)
                        color: root.themeOnSurfaceVariant
                        font.family: root.uiFontFamily
                        font.pixelSize: 13
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "File terlampir"
                        color: root.themeOnSurfaceVariant
                        font.family: root.uiFontFamily
                        font.pixelSize: 12
                        opacity: 0.7
                    }
                }
            }
        }
    }
}