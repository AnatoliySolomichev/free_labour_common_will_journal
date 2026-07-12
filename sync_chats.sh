#!/usr/bin/env bash
# Обновляет chats/ — снимок ~/.claude из dev-контейнера, БЕЗ .credentials.json.
# Транскрипты сохраняются в РОДНОМ формате Claude Code (projects/<путь>/<id>.jsonl),
# поэтому их можно вернуть в ~/.claude и открыть в Claude через /resume.
#
# Запускать на ХОСТЕ (нужен docker). Идемпотентно: зеркалит, лишнее удаляет.
#   CONTAINER=docker-dev-1  SRC=/root/.claude  PRUNE="cache paste-cache downloads plugins"
set -euo pipefail
CONTAINER="${CONTAINER:-docker-dev-1}"
SRC="${SRC:-/root/.claude}"
# Папки-кэши, которые регенерируются и не нужны в архиве. PRUNE="" — копировать всё.
PRUNE="${PRUNE:-cache paste-cache downloads plugins}"

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$REPO_DIR/chats"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

echo "→ docker cp $CONTAINER:$SRC …"
docker cp "$CONTAINER:$SRC" "$TMP/claude"

echo "→ удаляю секреты (.credentials.json на любой глубине)…"
find "$TMP/claude" -iname '.credentials.json' -delete 2>/dev/null || true

for d in $PRUNE; do rm -rf "${TMP:?}/claude/$d"; done

echo "→ зеркалю в chats/ …"
rm -rf "$DEST"; mkdir -p "$DEST"
cp -a "$TMP/claude/." "$DEST/"

cp "/home/solo/my/plans/планы 2024.11.23 git/ИИ_система.odg" "$REPO_DIR/AI_system.odg"

n=$(find "$DEST/projects" -name '*.jsonl' 2>/dev/null | wc -l | tr -d ' ')
echo "✔ chats/ обновлён из $CONTAINER:$SRC  —  сессий: $n, размер: $(du -sh "$DEST" | cut -f1)"
echo "  дальше:  git add -A && git commit -m \"journal: обновление чатов $(date +%F)\""
