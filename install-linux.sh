#!/bin/bash
# Installs the Claude Code voice brief on Linux.
# - copies the output styles, the hook script and the /grill-voice skill to ~/.claude/
# - merges the Stop/Notification hooks into ~/.claude/settings.json (with backup)
# - optional natural voice: CLAUDE_VOICE_PIPER=1 installs Piper in a venv and
#   downloads the pt_BR "faber" voice (about 63 MB, from Hugging Face)
set -euo pipefail

if [ "$(uname)" != "Linux" ]; then
  echo "This installer is for Linux. See README.md for macOS (install-mac.sh)."
  exit 1
fi

cd "$(dirname "$0")"

mkdir -p "$HOME/.claude/output-styles" "$HOME/.claude/hooks" "$HOME/.claude/skills/grill-voice" "$HOME/.claude/voice-brief"
cp output-styles/voz.md output-styles/voice.md "$HOME/.claude/output-styles/"
cp hooks/speak-brief.py "$HOME/.claude/hooks/speak-brief.py"
chmod +x "$HOME/.claude/hooks/speak-brief.py"
cp skills/grill-voice/SKILL.md "$HOME/.claude/skills/grill-voice/SKILL.md"

python3 - <<'PY'
import json
import shutil
import time
from pathlib import Path

settings_path = Path.home() / ".claude" / "settings.json"
settings = {}
if settings_path.exists():
    backup = settings_path.with_suffix(f".json.bak-{int(time.time())}")
    shutil.copy(settings_path, backup)
    print(f"Settings backup: {backup}")
    settings = json.loads(settings_path.read_text(encoding="utf-8") or "{}")

command = "python3 ~/.claude/hooks/speak-brief.py --hook"
hooks = settings.setdefault("hooks", {})
for event in ("Stop", "Notification"):
    groups = hooks.setdefault(event, [])
    already = any(
        h.get("command") == command
        for group in groups
        for h in group.get("hooks", [])
    )
    if not already:
        groups.append({"matcher": "", "hooks": [{"type": "command", "command": command}]})

settings_path.write_text(
    json.dumps(settings, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
)
print("Stop and Notification hooks configured.")
PY

if [ "${CLAUDE_VOICE_PIPER:-}" = "1" ]; then
  STATE="$HOME/.claude/voice-brief"
  python3 -m venv "$STATE/venv"
  "$STATE/venv/bin/pip" install -q piper-tts
  mkdir -p "$STATE/voices"
  base="https://huggingface.co/rhasspy/piper-voices/resolve/main/pt/pt_BR/faber/medium/pt_BR-faber-medium"
  for ext in onnx onnx.json; do
    curl -sSL -o "$STATE/voices/pt_BR-faber-medium.$ext" "$base.$ext"
  done
  echo "Piper voice installed."
elif ! command -v spd-say >/dev/null && ! command -v espeak-ng >/dev/null; then
  echo "No local TTS found. Install one: sudo apt install speech-dispatcher espeak-ng"
  echo "(or rerun with CLAUDE_VOICE_PIPER=1 for a natural voice)."
fi

echo "Testing the voice (you should hear a sentence)..."
python3 "$HOME/.claude/hooks/speak-brief.py" --test "Olá. O resumo falado do Claude Code está funcionando."

cat <<'MSG'

Done. In a new Claude Code session run:  /output-style Voz   (or Voice)
For English notifications: export CLAUDE_VOICE_LANG=en
Controls: python3 ~/.claude/hooks/speak-brief.py --repeat | --mute | --unmute
MSG
