#!/bin/bash
# Instala o resumo falado do Claude Code neste Mac.
# - copia o output style "Voz" e o script do hook para ~/.claude/
# - junta os hooks Stop/Notification ao ~/.claude/settings.json existente
#   (com backup, sem apagar nada que já esteja lá)
# - testa a voz local
set -euo pipefail

if [ "$(uname)" != "Darwin" ] && [ "${CLAUDE_VOICE_ALLOW_NON_MAC:-}" != "1" ]; then
  echo "Este instalador é para Mac. Veja o README.md para outros sistemas."
  exit 1
fi

cd "$(dirname "$0")"

mkdir -p "$HOME/.claude/output-styles" "$HOME/.claude/hooks" "$HOME/.claude/skills/grill-voice"
cp output-styles/voz.md "$HOME/.claude/output-styles/voz.md"
cp output-styles/voice.md "$HOME/.claude/output-styles/voice.md"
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
    print(f"Backup das configurações atuais: {backup}")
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
print("Hooks Stop e Notification configurados.")
PY

if [ "${CLAUDE_VOICE_LANG:-}" = "en" ]; then
  echo "Testing the voice (you should hear a sentence)..."
  python3 "$HOME/.claude/hooks/speak-brief.py" --test \
    "Hello. The Claude Code voice brief is working."
else
  echo "Testando a voz (você deve ouvir uma frase)..."
  python3 "$HOME/.claude/hooks/speak-brief.py" --test \
    "Olá. O resumo falado do Claude Code está funcionando."
fi

cat <<'EOF'

Pronto. Agora:
1. Abra uma sessão nova do Claude Code e rode:  /output-style Voz
   (English: /output-style Voice, and export CLAUDE_VOICE_LANG=en)
   (se o comando não existir na sua versão: /config -> Output style -> Voz)
2. Peça qualquer tarefa. No fim da resposta, você ouve o resumo.
3. Para ser entrevistado por voz, uma pergunta por vez: /grill-voice <tema>

Controles úteis (crie aliases se quiser):
  python3 ~/.claude/hooks/speak-brief.py --repeat   # repete o último resumo
  python3 ~/.claude/hooks/speak-brief.py --mute     # silencia
  python3 ~/.claude/hooks/speak-brief.py --unmute   # volta a falar

A voz usada é a voz do sistema do macOS. Para a voz natural da Siri,
selecione uma voz Siri em português em System Settings -> Accessibility
-> Spoken Content -> System Voice. Vozes da Siri só falam quando são a
voz do sistema; o script chama `say` sem -v de propósito.
EOF
