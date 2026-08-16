# Quickshell AI Widget (Super + A)

Widget AI overlay desktop interaktif berbasis **Quickshell (QML)** & **Python Gemini API** untuk Hyprland (Wayland).

## 📁 Struktur File & Path Konfigurasi Lengkap

- **Frontend Overlay (Quickshell QML):**
  - Path: `~/.config/quickshell/ai-widget/shell.qml`
- **Backend Python Script (Gemini Integration):**
  - Path: `~/.config/ai-widget/gemini.py`
  - Env File (API Key): `~/.config/ai-widget/gemini.env`
- **Toggle Script (Super + A Execution):**
  - Path: `~/.local/bin/toggle-ai-widget`
- **Hyprland Keybinding Config:**
  - Path: `~/.config/hypr/hyprland/keybinds.lua` (`create_bind("SUPER + A", ...)`)
- **State & History Chat Runtime:**
  - Path: `~/.local/state/ai-widget/` (`ai-widget-history.json` & `ai-widget-settings.json`)

---

## ⚡ Petunjuk Instalasi & Setup

### 1. Salin File Konfigurasi ke Sistem

```bash
# Salin konfigurasi Quickshell frontend
mkdir -p ~/.config/quickshell/ai-widget
cp quickshell/shell.qml ~/.config/quickshell/ai-widget/shell.qml

# Salin script Python backend
mkdir -p ~/.config/ai-widget
cp backend/gemini.py ~/.config/ai-widget/gemini.py

# Buat file gemini.env untuk masukan API Key
echo "GEMINI_API_KEY=your_gemini_api_key_here" > ~/.config/ai-widget/gemini.env

# Salin launcher script ke ~/.local/bin
cp toggle-ai-widget.sh ~/.local/bin/toggle-ai-widget
chmod +x ~/.local/bin/toggle-ai-widget
```

### 2. Atur Keybinding di Hyprland

Tambahkan baris berikut pada file konfigurasi keybinding Hyprland Anda (`~/.config/hypr/hyprland.conf` atau `keybinds.lua`):

```lua
create_bind("SUPER + A", hl.dsp.exec_cmd("~/.local/bin/toggle-ai-widget"), release)
```

Atau jika menggunakan `hyprland.conf` standar:

```ini
bindr = SUPER, A, exec, ~/.local/bin/toggle-ai-widget
```

---

## 🚀 Cara Menjalankan

Tekan tombol **`Super + A`** di keyboard untuk membuka atau menutup overlay AI Widget.

Atau jalankan manual via terminal:
```bash
quickshell -c ~/.config/quickshell/ai-widget
```
