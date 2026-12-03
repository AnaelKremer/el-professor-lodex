#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local/share/el-professor-lodex"
DATA_DIR="${LODEX_DATA_DIR:-$HOME/lodex-data}"
BASHRC="$HOME/.bashrc"

MARKER_START="# >>> El Professor LODEX >>>"
MARKER_END="# <<< El Professor LODEX <<<"

echo
echo "=========================================="
echo "  Installation d'El Professor LODEX"
echo "  Version 0.1.0 — POC"
echo "=========================================="
echo

# Vérification des dépendances

MISSING=()

for CMD in bash curl jq fzf node npm column find stat clear \
           cut cat basename dirname sleep mktemp; do

  if ! command -v "$CMD" >/dev/null 2>&1; then
    MISSING+=("$CMD")
  fi

done

if (( ${#MISSING[@]} > 0 )); then
  echo "Dépendances manquantes :"

  printf '  - %s\n' "${MISSING[@]}"

  echo
  echo "Installez ces dépendances avant de poursuivre."
  exit 1
fi

echo "✓ Dépendances système disponibles."

# Vérification des versions

if ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 22 ? 0 : 1)'; then
  echo "Node.js 22 ou supérieur est nécessaire."
  exit 1
fi

if ! jq -en '1 | IN(1)' >/dev/null 2>&1; then
  echo "Une version compatible de jq est nécessaire (1.6 ou supérieure)."
  exit 1
fi

if ! curl --help all | grep -F -- '--fail-with-body' >/dev/null; then
  echo "curl 7.76 ou supérieur est nécessaire."
  exit 1
fi

echo "✓ Versions des dépendances vérifiées."

# Vérification des fichiers sources

FILES=(
  lodex-functions.sh
  lodex-wait-job.cjs
  package.json
  package-lock.json
)

for FILE in "${FILES[@]}"; do

  if [[ ! -f "$SOURCE_DIR/$FILE" ]]; then
    echo "Fichier manquant : $FILE"
    exit 1
  fi

done

bash -n "$SOURCE_DIR/lodex-functions.sh"
node --check "$SOURCE_DIR/lodex-wait-job.cjs"

echo "✓ Fichiers sources vérifiés."

# Installation

mkdir -p "$INSTALL_DIR"
mkdir -p "$DATA_DIR"

if [[ "$SOURCE_DIR" != "$INSTALL_DIR" ]]; then

  for FILE in "${FILES[@]}"; do
    cp -- "$SOURCE_DIR/$FILE" "$INSTALL_DIR/$FILE"
  done

fi

echo "✓ Fichiers installés dans $INSTALL_DIR"

# Installation des dépendances Node.js

echo
echo "Installation des dépendances Node.js..."

(
  cd "$INSTALL_DIR"
  npm ci --omit=dev --ignore-scripts
)

echo "✓ Dépendances Node.js installées."

# Configuration de Bash

touch "$BASHRC"

if ! grep -Fxq "$MARKER_START" "$BASHRC"; then

  cat >> "$BASHRC" <<'EOF'

# >>> El Professor LODEX >>>
if [[ -f "$HOME/.local/share/el-professor-lodex/lodex-functions.sh" ]]; then
  source "$HOME/.local/share/el-professor-lodex/lodex-functions.sh"
fi
# <<< El Professor LODEX <<<
EOF

  echo "✓ Configuration Bash ajoutée."

else

  echo "✓ Configuration Bash déjà présente."

fi

# Fin de l'installation

echo
echo "=========================================="
echo "  Installation terminée avec succès !"
echo "=========================================="
echo
echo "Programme : $INSTALL_DIR"
echo "Données   : $DATA_DIR"
echo
echo "Pour commencer, exécutez :"
echo
echo "  source ~/.bashrc"
echo "  el-professor-lodex"
echo
echo "Pour consulter les commandes disponibles :"
echo
echo "  lodex-help"
echo