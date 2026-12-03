#!/usr/bin/env bash

set -euo pipefail

INSTALL_DIR="$HOME/.local/share/el-professor-lodex"
BASHRC="$HOME/.bashrc"

MARKER_START="# >>> El Professor LODEX >>>"
MARKER_END="# <<< El Professor LODEX <<<"

echo
echo "=========================================="
echo "  Désinstallation d'El Professor LODEX"
echo "=========================================="
echo

echo "Les éléments suivants seront supprimés :"
echo
echo "  - $INSTALL_DIR"
echo "  - La configuration du professeur dans ~/.bashrc"
echo
echo "Vos jeux de données seront conservés."
echo

read -r -p "Confirmer la désinstallation ? [o/N] " CONFIRM

if [[ ! "$CONFIRM" =~ ^[oO]$ ]]; then
  echo "Désinstallation annulée."
  exit 0
fi

# Suppression de la configuration Bash

if [[ -f "$BASHRC" ]] &&
   grep -Fxq "$MARKER_START" "$BASHRC"; then

  if ! grep -Fxq "$MARKER_END" "$BASHRC"; then
    echo "Bloc de configuration incomplet."
    echo "Désinstallation interrompue."
    exit 1
  fi

  BACKUP=$(mktemp "$HOME/.bashrc.before-lodex.XXXXXXXX")
  cp -p -- "$BASHRC" "$BACKUP"

  sed -i \
    '/^# >>> El Professor LODEX >>>$/,/^# <<< El Professor LODEX <<<$/d' \
    "$BASHRC"

  echo "✓ Configuration Bash supprimée."
  echo "  Sauvegarde : $BACKUP"

fi

# Suppression du programme

if [[ -d "$INSTALL_DIR" ]]; then

  rm -rf -- "$INSTALL_DIR"

  echo "✓ Programme et dépendances supprimés."

else

  echo "Le programme n'est pas installé."

fi

echo
echo "=========================================="
echo "  Désinstallation terminée."
echo "=========================================="
echo
echo "Vos jeux de données ont été conservés."
echo "Ouvrez un nouveau terminal pour terminer."
echo