#!/usr/bin/env python3

import sys
import json
import base64
import mimetypes
import urllib.request
import urllib.error
from pathlib import Path


# ============================================================
# CONFIG
# ============================================================

DEFAULT_MODEL = "gemini-3.6-flash"

CONFIG_DIR = Path.home() / ".config" / "ai-widget"
KEY_FILE = CONFIG_DIR / "gemini.env"

STATE_DIR = Path.home() / ".local" / "state" / "caelestia"
HISTORY_FILE = STATE_DIR / "ai-widget-history.json"
SETTINGS_FILE = STATE_DIR / "ai-widget-settings.json"


# ============================================================
# LIMITS
# ============================================================

# Gemini inline data:
# - general files: up to 100 MB per request
# - PDF: up to 50 MB
MAX_FILE_SIZE = 100 * 1024 * 1024
MAX_PDF_SIZE = 50 * 1024 * 1024


# ============================================================
# SUPPORTED MIME TYPES
# ============================================================

SUPPORTED_MIME_TYPES = {
    # Images
    "image/bmp",
    "image/jpeg",
    "image/png",
    "image/webp",

    # Documents / text
    "application/pdf",
    "application/json",

    "text/plain",
    "text/csv",
    "text/html",
    "text/css",
    "text/xml",
    "text/rtf",
    "text/javascript",

    # Video
    "video/mp4",
    "video/mpeg",
    "video/quicktime",
    "video/avi",
    "video/x-flv",
    "video/mpg",
    "video/webm",
    "video/wmv",
    "video/3gpp",

    # Audio
    "audio/wav",
    "audio/mp3",
    "audio/mpeg",
    "audio/aiff",
    "audio/aac",
    "audio/ogg",
    "audio/flac",
}


# ============================================================
# OUTPUT
# ============================================================

def output(data):
    print(
        json.dumps(
            data,
            ensure_ascii=False
        ),
        flush=True
    )


# ============================================================
# API KEY
# ============================================================

def get_api_key():
    if not KEY_FILE.exists():
        return None

    try:
        for line in KEY_FILE.read_text().splitlines():
            line = line.strip()

            if line.startswith("GEMINI_API_KEY="):
                return (
                    line
                    .split("=", 1)[1]
                    .strip()
                    .strip('"')
                    .strip("'")
                )

    except Exception:
        return None

    return None


# ============================================================
# SETTINGS
# ============================================================

def load_settings():
    try:
        if SETTINGS_FILE.exists():
            data = json.loads(
                SETTINGS_FILE.read_text()
            )

            if isinstance(data, dict):
                return data

    except Exception:
        pass

    return {
        "model": DEFAULT_MODEL
    }


def save_settings(settings):
    STATE_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    SETTINGS_FILE.write_text(
        json.dumps(
            settings,
            ensure_ascii=False,
            indent=2
        )
    )


# ============================================================
# HISTORY
# ============================================================

def get_history_file(session_id=None):
    if session_id:
        clean_id = "".join(c for c in session_id if c.isalnum() or c in ("-", "_"))
        if clean_id:
            return STATE_DIR / f"ai-widget-history-{clean_id}.json"
    return HISTORY_FILE


def load_history(session_id=None):
    history_file = get_history_file(session_id)
    try:
        if history_file.exists():
            data = json.loads(
                history_file.read_text()
            )

            if isinstance(data, list):
                return data

    except Exception:
        pass

    return []


def save_history(history, session_id=None):
    STATE_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    history_file = get_history_file(session_id)
    history_file.write_text(
        json.dumps(
            history,
            ensure_ascii=False,
            indent=2
        )
    )


def clear_history(session_id=None):
    history_file = get_history_file(session_id)
    if history_file.exists():
        try:
            history_file.unlink()
        except Exception:
            save_history([], session_id)
    else:
        save_history([], session_id)


# ============================================================
# MODEL
# ============================================================

def get_model():
    settings = load_settings()

    model = settings.get(
        "model",
        DEFAULT_MODEL
    )

    if not isinstance(model, str):
        model = DEFAULT_MODEL

    return model


def set_model(model):
    settings = load_settings()

    settings["model"] = model

    save_settings(settings)


# ============================================================
# MIME TYPE
# ============================================================

def get_mime_type(file_path):
    file_path = Path(file_path)

    mime_type, _ = mimetypes.guess_type(
        str(file_path)
    )

    if mime_type:
        return mime_type.lower()

    # Fallback berdasarkan ekstensi
    extension = file_path.suffix.lower()

    extension_map = {
        ".md": "text/plain",
        ".markdown": "text/plain",

        ".log": "text/plain",
        ".yaml": "text/plain",
        ".yml": "text/plain",

        ".js": "text/javascript",

        ".json": "application/json",

        ".htm": "text/html",
        ".html": "text/html",

        ".xml": "text/xml",

        ".csv": "text/csv",

        ".rtf": "text/rtf",

        ".pdf": "application/pdf",

        ".png": "image/png",
        ".jpg": "image/jpeg",
        ".jpeg": "image/jpeg",
        ".webp": "image/webp",
        ".bmp": "image/bmp",

        ".mp4": "video/mp4",
        ".mpeg": "video/mpeg",
        ".mpg": "video/mpg",
        ".mov": "video/quicktime",
        ".avi": "video/avi",
        ".webm": "video/webm",
        ".wmv": "video/wmv",
        ".flv": "video/x-flv",
        ".3gp": "video/3gpp",

        ".wav": "audio/wav",
        ".mp3": "audio/mpeg",
        ".aac": "audio/aac",
        ".ogg": "audio/ogg",
        ".flac": "audio/flac",
        ".aiff": "audio/aiff",
    }

    return extension_map.get(extension)


# ============================================================
# FILE PART
# ============================================================

def build_file_part(file_path):
    file = Path(file_path).expanduser()

    if not file.exists():
        return None, (
            f"File tidak ditemukan: {file}"
        )

    if not file.is_file():
        return None, (
            f"Path bukan file: {file}"
        )

    try:
        file_size = file.stat().st_size
    except Exception as e:
        return None, (
            f"Gagal membaca ukuran file: {e}"
        )

    if file_size == 0:
        return None, (
            "File kosong."
        )

    if file_size > MAX_FILE_SIZE:
        return None, (
            "File terlalu besar. "
            "Batas inline Gemini adalah 100 MB."
        )

    mime_type = get_mime_type(file)

    if not mime_type:
        return None, (
            f"Tipe file tidak dikenali: {file.suffix or 'tanpa ekstensi'}"
        )

    if mime_type not in SUPPORTED_MIME_TYPES:
        return None, (
            f"Tipe file belum didukung Gemini: {mime_type}"
        )

    if (
        mime_type == "application/pdf"
        and file_size > MAX_PDF_SIZE
    ):
        return None, (
            "PDF terlalu besar. "
            "Batas inline PDF adalah 50 MB."
        )

    try:
        file_data = base64.b64encode(
            file.read_bytes()
        ).decode("ascii")

    except Exception as e:
        return None, (
            f"Gagal membaca file: {e}"
        )

    return {
        "inline_data": {
            "mime_type": mime_type,
            "data": file_data
        }
    }, None


# ============================================================
# API
# ============================================================

def generate(
    model,
    prompt,
    file_path=None,
    session_id=None
):
    api_key = get_api_key()

    if not api_key:
        return {
            "ok": False,
            "error": (
                "API key belum diset. "
                "Isi ~/.config/ai-widget/gemini.env"
            )
        }

    history = load_history(session_id)

    user_parts = []

    # --------------------------------------------------------
    # TEXT
    # --------------------------------------------------------

    if prompt:
        user_parts.append({
            "text": prompt
        })

    # --------------------------------------------------------
    # FILE
    # --------------------------------------------------------

    if file_path:
        file_part, error = build_file_part(
            file_path
        )

        if error:
            return {
                "ok": False,
                "error": error
            }

        user_parts.append(file_part)

    # --------------------------------------------------------
    # EMPTY REQUEST
    # --------------------------------------------------------

    if not user_parts:
        return {
            "ok": False,
            "error": "Pesan dan file kosong."
        }

    # --------------------------------------------------------
    # ADD USER MESSAGE TO HISTORY
    # --------------------------------------------------------

    history.append({
        "role": "user",
        "parts": user_parts
    })

    # --------------------------------------------------------
    # API URL
    # --------------------------------------------------------

    api_url = (
        "https://generativelanguage.googleapis.com/"
        "v1beta/models/"
        f"{model}:generateContent"
    )

    payload = {
        "contents": history
    }

    data = json.dumps(
        payload,
        ensure_ascii=False
    ).encode("utf-8")

    request = urllib.request.Request(
        api_url,
        data=data,
        headers={
            "Content-Type": "application/json",
            "x-goog-api-key": api_key,
        },
        method="POST",
    )

    # --------------------------------------------------------
    # REQUEST
    # --------------------------------------------------------

    try:
        with urllib.request.urlopen(
            request,
            timeout=120
        ) as response:

            result = json.loads(
                response.read().decode("utf-8")
            )

        candidates = result.get(
            "candidates",
            []
        )

        if not candidates:
            return {
                "ok": False,
                "error": (
                    "Gemini tidak "
                    "mengembalikan jawaban."
                )
            }

        parts = (
            candidates[0]
            .get("content", {})
            .get("parts", [])
        )

        reply = "".join(
            part.get("text", "")
            for part in parts
            if "text" in part
        ).strip()

        if not reply:
            return {
                "ok": False,
                "error": (
                    "Response Gemini kosong."
                )
            }

        # ----------------------------------------------------
        # SAVE MODEL RESPONSE
        # ----------------------------------------------------

        history.append({
            "role": "model",
            "parts": [
                {
                    "text": reply
                }
            ]
        })

        save_history(history, session_id)

        return {
            "ok": True,
            "reply": reply,
            "model": model
        }

    # --------------------------------------------------------
    # HTTP ERROR
    # --------------------------------------------------------

    except urllib.error.HTTPError as e:

        body = e.read().decode(
            "utf-8",
            errors="replace"
        )

        try:
            detail = json.loads(body)

            message = (
                detail
                .get("error", {})
                .get("message", body)
            )

        except Exception:
            message = body

        return {
            "ok": False,
            "error": (
                f"Gemini API HTTP {e.code}: "
                f"{message}"
            ),
            "model": model
        }

    # --------------------------------------------------------
    # OTHER ERROR
    # --------------------------------------------------------

    except Exception as e:

        return {
            "ok": False,
            "error": str(e),
            "model": model
        }


# ============================================================
# COMMAND LINE
# ============================================================

def main():
    session_id = None
    if "--session" in sys.argv:
        idx = sys.argv.index("--session")
        if idx + 1 < len(sys.argv):
            session_id = sys.argv[idx + 1].strip()
            sys.argv.pop(idx + 1)
            sys.argv.pop(idx)

    if len(sys.argv) < 2:
        output({
            "ok": False,
            "error": "Tidak ada command."
        })

        sys.exit(1)

    command = sys.argv[1]

    # ========================================================
    # GET HISTORY
    # ========================================================

    if command == "--history":

        output({
            "ok": True,
            "history": load_history(session_id)
        })

        return

    # ========================================================
    # CLEAR HISTORY
    # ========================================================

    if command == "--clear":

        clear_history(session_id)

        output({
            "ok": True
        })

        return

    # ========================================================
    # GET MODEL
    # ========================================================

    if command == "--get-model":

        output({
            "ok": True,
            "model": get_model()
        })

        return

    # ========================================================
    # SET MODEL
    # ========================================================

    if command == "--set-model":

        if len(sys.argv) < 3:
            output({
                "ok": False,
                "error": "Model tidak diberikan."
            })

            sys.exit(1)

        model = sys.argv[2].strip()

        if not model:
            output({
                "ok": False,
                "error": "Model kosong."
            })

            sys.exit(1)

        set_model(model)

        output({
            "ok": True,
            "model": model
        })

        return

    # ========================================================
    # CHAT
    # ========================================================

    if len(sys.argv) < 3:

        output({
            "ok": False,
            "error": "Pesan tidak diberikan."
        })

        sys.exit(1)

    model = sys.argv[1]

    prompt = sys.argv[2].strip()

    file_path = None

    # ========================================================
    # FILE ARGUMENT
    # ========================================================

    if "--file" in sys.argv:

        file_index = sys.argv.index(
            "--file"
        )

        if file_index + 1 < len(sys.argv):

            file_path = (
                sys.argv[
                    file_index + 1
                ].strip()
            )

    # ========================================================
    # EMPTY REQUEST
    # ========================================================

    if not prompt and not file_path:

        output({
            "ok": False,
            "error": (
                "Pesan dan file kosong."
            )
        })

        sys.exit(1)

    # ========================================================
    # GENERATE
    # ========================================================

    result = generate(
        model=model,
        prompt=prompt,
        file_path=file_path,
        session_id=session_id
    )

    output(result)


# ============================================================
# ENTRY POINT
# ============================================================

if __name__ == "__main__":
    main()
