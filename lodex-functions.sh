#!/usr/bin/env bash

# Emplacement du script principal
LODEX_SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"


# Nettoyage de la session locale
lodex-clear-session() {

  if [[ -n "${LODEX_COOKIE_FILE:-}" ]]; then
    rm -f -- "$LODEX_COOKIE_FILE" || return 1
  fi

  unset TOKEN API INSTANCE LODEX_COOKIE_FILE

}

# Déconnexion
lodex-logout() {

  lodex-clear-session || return 1

  lodex-success "Session locale fermée."

}

# Vérification de la connexion
lodex-require-session() {

  if [[ -z "${TOKEN:-}" ||
        -z "${API:-}" ||
        -z "${INSTANCE:-}" ||
        -z "${LODEX_COOKIE_FILE:-}" ||
        ! -f "${LODEX_COOKIE_FILE:-}" ]]; then

    echo "Vous devez d'abord vous connecter avec lodex-login." >&2
    return 1

  fi

}

# Communication avec l'API LODEX
lodex() {

  lodex-require-session || return 1

  curl -sS -b "$LODEX_COOKIE_FILE" \
    -H "X-Lodex-Tenant: $INSTANCE" \
    -H @<(printf 'Authorization: Bearer %s\n' "$TOKEN") \
    -H "Accept: application/json" \
    -H "Content-Type: application/json" "$@"

}

lodex-login() {
  local ENVIRONMENT BASE_URL USERNAME PASSWORD LOGIN_RESULT ROLE PAYLOAD
  lodex-clear-session || return 1
  TOKEN=""
  API=""
  INSTANCE=""
  ENVIRONMENT=$(printf '%s\n' Local Distant | fzf --reverse --height=30% --prompt="Environnement LODEX > ") || return 1
  case "$ENVIRONMENT" in
    Local) read -e -i "http://localhost:3000" -p "Adresse LODEX : " BASE_URL || return 1 ;;
    Distant) read -e -p "Adresse LODEX : " BASE_URL || return 1 ;;
    *) return 1 ;;
  esac
  BASE_URL="${BASE_URL%%\#*}"
  BASE_URL="${BASE_URL%%\?*}"
  BASE_URL="${BASE_URL%/}"
  if [[ "$BASE_URL" == */instance/* ]]; then
    INSTANCE="${BASE_URL#*/instance/}"
    INSTANCE="${INSTANCE%%/*}"
    BASE_URL="${BASE_URL%%/instance/*}"
  fi
  BASE_URL="${BASE_URL%/instance}"
  BASE_URL="${BASE_URL%/api}"
  if [[ "$BASE_URL" != https://* && "$BASE_URL" != http://localhost:* && "$BASE_URL" != http://127.0.0.1:* && "$BASE_URL" != http://localhost && "$BASE_URL" != http://127.0.0.1 ]]; then
    echo "Utilisez une adresse HTTPS pour un serveur distant."
    return 1
  fi
  API="$BASE_URL/api"
  read -e -i "$INSTANCE" -p "Nom de l'instance : " INSTANCE || return 1
  [[ -n "$INSTANCE" ]] || return 1
  read -e -i admin -p "Identifiant : " USERNAME || return 1
  read -r -s -p "Mot de passe : " PASSWORD || return 1
  echo
  PAYLOAD=$(printf '%s' "$PASSWORD" | jq -Rs --arg username "$USERNAME" '{username:$username,password:.}') || return 1
  unset PASSWORD
  if [[ -n "${LODEX_COOKIE_FILE:-}" ]]; then
    rm -f -- "$LODEX_COOKIE_FILE"
  fi
  LODEX_COOKIE_FILE=$(mktemp "${TMPDIR:-/tmp}/lodex-cookies.XXXXXXXX") || return 1
  LOGIN_RESULT=$(printf '%s' "$PAYLOAD" | curl -sS --fail-with-body \
    -c "$LODEX_COOKIE_FILE" -X POST "$API/login" \
    -H "X-Lodex-Tenant: $INSTANCE" -H "Accept: application/json" \
    -H "Content-Type: application/json" --data-binary @-) || {
      echo "Échec de la connexion."
      lodex-clear-session
      return 1
    }
  unset PAYLOAD
  TOKEN=$(printf '%s' "$LOGIN_RESULT" | jq -er '.token | select(type == "string" and length > 0)') || {
    echo "Aucun jeton valide reçu. Vérifiez l'adresse et les identifiants."
    lodex-clear-session
    return 1
  }
  ROLE=$(printf '%s' "$LOGIN_RESULT" | jq -r '.role // empty')
  if ! lodex --fail-with-body "$API/dataset/columns" | jq -e '.columns | type == "array"' >/dev/null; then
    echo "Accès à l'administration impossible."
    lodex-clear-session
    return 1
  fi
  echo "✓ Connexion réussie."
  echo "Environnement : $ENVIRONMENT"
  echo "API           : $API"
  echo "Instance      : $INSTANCE"
  echo "Rôle          : $ROLE"
}

lodex-welcome() {
  clear

  echo "=================================================="
  echo "              EL PROFESSOR LODEX"
  echo "=================================================="
  echo
  echo '                                                   @'
  echo '                                                  @@'
  echo '                                                  @                  @'
  echo '            @                                    @                  @'
  echo '             @@                                                    @'
  echo '               @'
  echo '                                     @'
  echo '                                    @'
  echo '                                    @ @'
  echo '                                   @@'
  echo '                                    @   @@                  @@'
  echo '                             @@@%+-:::::::::::=#@@         @% @%-@@'
  echo '        @@=*@@           @@::::::::::::::::::::::::-@@    @:@:::::::=@@'
  echo '           %:::%@     @@:::::::::::::::::::::::::::::::@@@:::::::::::::@@'
  echo '        @@@*-::::=@  @::#%-:::::-%*::::::::::::+%-::::::-%*:::::::::::::-@'
  echo '     @@::::::::::::%=:@:::::::::...*=::::::::*=:::::::::+:.=%::::::%@@-:::@'
  echo '   @*:::::::::::::@:*=::::::::@  .::=-::::::@::::::::::@...::@==@%=:::%::::@'
  echo '  @::::::::::::::%:==:::::::+-  =::::@:::::*::::::::::@. :::::@@@::%%=:#::::@'
  echo ' %::@%:::*+::-@:*@@%:::::::@  =::::::@=====@:::::::::#. +:::::@:::@=*+-#:=:@+@'
  echo '@@  %::::#::::::%==#:::::=:.:+:::::::@@*=+@@:::::::::. %::::::%:@@@=%=*=-==%@@         @@'
  echo '   @::::#:-=@%=:-=:%::::+  @::::::::@:::::::#:::::-.. %::::::*::@=@%*=@:+++#@'
  echo '   %+=+:*==@==#-:::-=::. :-:::::::*+::@::-@::@=:::...*::::::%:::*====%+=+++#@'
  echo '  @=*@+::@===@+@:::::@..::::::::-@::::#::::%::-@:::.::::::##::::*===%*=+=@+@'
  echo '  @#@@===@===%==::::::=%@*===%@*@::::::::::*::::@=%@@@@%*=::::::@@@%+++++@%@'
  echo '   @ @#+++@====@:::::::::::::::@:::::::::::::::::+::::::::::::::%++=++=+@ @'
  echo '      @+=+++@#*@::::::::::::::@::::%#::::#@-::::@::::::::::::::@++=++@=@'
  echo '       %=*%+++++%:::::::::::::@:-@%%@*-*@%%%%@@%@:::::::::::::+*+==+@@@'
  echo '       @+# @==+=+@:::::::::::::::@%%@@%###%%@%%%@:::::::::::::%++++@ @'
  echo '        @#  @#++%+@=::::::::::::::@************#+::::::::::::@#++%@'
  echo '              @#@@@@@:::::::::::::@************@:::::::::::*%@@%@'
  echo '                @     @*:::::::::::%#*********@:::::::::::@'
  echo '                        @@=::::::::::@#*****@+:::::::::-@'
  echo '                            @@-:::::::::**::::::::::@@@'
  echo '                                 @@@@@#=::::-*@@@@'
  echo '        @                                                                    @'
  echo '      @                                                                        @'
  echo '    @'
  echo '                                      @'
  echo '                                      @'
  echo
  echo "Bonjour ! Vous avez fait appel au professeur LODEX."
  echo
  echo "Vous avez plein de données et vous avez la flemme"
  echo "de tout configurer ?"
  echo
  echo "Je suis là pour vous aider !"
  echo
  echo "En quelques étapes, nous allons transformer vos"
  echo "données brutes en un véritable site LODEX."
  echo
  echo "Je m'occupe de la technique, vous faites les choix."
  echo
  echo "Alors, au travail... enfin, surtout moi !"
  echo
  echo "=================================================="
  echo
  echo "Pour commencer, où allons-nous travailler ?"
  echo
}

lodex-import() (

  lodex-require-session || return 1

  local DIRECTORY
  local FILE
  local LOADER
  local SIZE
  local UPLOAD_ID
  local CONFIRM

  # Sélection du dossier
  read -e -i "${LODEX_DATA_DIR:-$HOME/lodex-data}/" -p "Dossier de recherche : " DIRECTORY

  if [[ ! -d "$DIRECTORY" ]]; then
    echo "Dossier introuvable."
    return 1
  fi

  # Sélection du fichier
  FILE=$(find "$DIRECTORY" -mindepth 1 \
      \( -name '.*' -o -name node_modules \) -prune \
      -o -type f -print 2>/dev/null |
    fzf --prompt="Fichier > " --height=60% --reverse)

  if [[ -z "$FILE" ]]; then
    echo "Import annulé."
    return 1
  fi

  # Sélection du loader
  LOADER=$(lodex "$API/loader" |
    jq -r '.[] | select(.name != "blank") | .name' |
    fzf --prompt="Loader > " --height=60% --reverse)

  if [[ -z "$LOADER" ]]; then
    echo "Import annulé."
    return 1
  fi

  # Récapitulatif
  echo
  echo "Instance : $INSTANCE"
  echo "Fichier  : $FILE"
  echo "Loader   : $LOADER"
  echo

  lodex-confirm "Confirmer l'import ?" n || return $?

  if [[ "$CONFIRM" != "o" && "$CONFIRM" != "O" ]]; then
    echo "Import annulé."
    return 1
  fi

  # Préparation de l'import
  local WATCH_DIR WATCH_PID RESPONSE DATA COUNT i
  local WATCH_SCRIPT="$LODEX_SCRIPT_DIR/lodex-wait-job.cjs"

  SIZE=$(stat -c%s "$FILE") || return 1
  UPLOAD_ID=$(cat /proc/sys/kernel/random/uuid) || return 1

  if [[ ! -f "$WATCH_SCRIPT" ]]; then
    echo "Programme de surveillance introuvable."
    return 1
  fi

  WATCH_DIR=$(mktemp -d) || return 1

  cleanup() {
    if [[ -n "${WATCH_PID:-}" ]]; then
      kill "$WATCH_PID" 2>/dev/null || true
      wait "$WATCH_PID" 2>/dev/null || true
    fi

    rm -rf -- "$WATCH_DIR"
  }

  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  echo

  # Connexion Socket.IO
  node "$WATCH_SCRIPT" \
    "${API%/api}" \
    "$INSTANCE" \
    "$WATCH_DIR/ready" \
    "${LODEX_IMPORT_TIMEOUT:-7200}" &

  WATCH_PID=$!

  # Attente de la connexion
  for ((i=0; i<150; i++)); do
    [[ -f "$WATCH_DIR/ready" ]] && break

    if ! kill -0 "$WATCH_PID" 2>/dev/null; then
      echo "Impossible de surveiller l'import."
      return 1
    fi

    sleep 0.1
  done

  if [[ ! -f "$WATCH_DIR/ready" ]]; then
    echo "Connexion Socket.IO non établie."
    return 1
  fi

  # Envoi du fichier
  RESPONSE=$(curl -sS --fail-with-body \
    -b "$LODEX_COOKIE_FILE" \
    -H "X-Lodex-Tenant: $INSTANCE" \
    -H @<(printf 'Authorization: Bearer %s\n' "$TOKEN") \
    -H "Accept: application/json" \
    -F "file=@$FILE" \
    -F "resumableChunkNumber=1" \
    -F "resumableTotalChunks=1" \
    -F "resumableTotalSize=$SIZE" \
    -F "resumableCurrentChunkSize=$SIZE" \
    -F "resumableIdentifier=$UPLOAD_ID" \
    -F "resumableFilename=$(basename "$FILE")" \
    "$API/upload/$LOADER") || {
      echo
      echo "Erreur lors du transfert du fichier."
      echo "$RESPONSE"
      return 1
    }

  if ! jq -e '.status == "pending"' \
    <<< "$RESPONSE" >/dev/null; then
    echo
    echo "Réponse inattendue du serveur :"
    echo "$RESPONSE"
    return 1
  fi

  # Attente de la fin effective de l'import
  if ! wait "$WATCH_PID"; then
    WATCH_PID=""
    echo "Impossible de confirmer la réussite de l'import."
    return 1
  fi

  WATCH_PID=""

  # Nombre de documents disponibles
  DATA=$(lodex --fail-with-body \
    "$API/dataset?limit=1") || return 1

  COUNT=$(jq -er '.count | numbers' <<< "$DATA") || return 1

  echo "Documents disponibles : $COUNT"
  echo

  return 0
)

# Détection des types de valeurs JSON
lodex-jq-type-definition() {
  cat <<'JQ'
def lodex_type:
  if type == "null" then
    empty
  elif type == "array" then
    (map(select(. != null) | type) | unique) as $types
    | if ($types | length) == 0 then
        empty
      elif $types == ["object"] then
        "array<object>"
      elif $types == ["array"] then
        "array<array>"
      elif $types == ["string"]
        or $types == ["number"]
        or $types == ["boolean"] then
        "array"
      else
        "array<mixed>"
      end
  else
    type
  end;
JQ
}

lodex-create-fields() {

  lodex-require-session || return 1

  local STRING_FORMAT="none"
  local ARRAY_FORMAT="none"
  local NUMBER_FORMAT="none"
  local BOOLEAN_FORMAT="none"
  local CAPITALIZE=false
  local INTERACTIVE=false
  local CONVERT_NUMBER=true
  local CONVERT_BOOLEAN=true
  local FINAL_TYPE
  local CONFIRM
  local NUMBER_COUNT BOOLEAN_COUNT STRING_COUNT
  local TYPE_COUNTS SELECTED
  local SAMPLE=100
  local IDS LABEL_ACTION COUNT=0

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --string|--array|--number|--boolean|--sample)
        if [[ $# -lt 2 || -z "$2" || "$2" == --* ]]; then
          echo "Valeur manquante pour l'option $1." >&2
          return 1
        fi
        ;;
    esac

    case "$1" in
      --auto)
        STRING_FORMAT="paragraph"
        ARRAY_FORMAT="list"
        NUMBER_FORMAT="paragraph"
        BOOLEAN_FORMAT="paragraph"
        shift ;;
      --string) STRING_FORMAT="$2"; shift 2 ;;
      --array) ARRAY_FORMAT="$2"; shift 2 ;;
      --number) NUMBER_FORMAT="$2"; shift 2 ;;
      --boolean) BOOLEAN_FORMAT="$2"; shift 2 ;;
      --interactive) INTERACTIVE=true; shift ;;
      --capitalize) CAPITALIZE=true; shift ;;
      --sample) SAMPLE="$2"; shift 2 ;;
      *)
        echo "Option inconnue : $1"
        return 1 ;;
    esac
  done

  if [[ ! "$SAMPLE" =~ ^[1-9][0-9]*$ ]]; then
    echo "Taille d'échantillon invalide."
    return 1
  fi

  local FIELDS DATASET_COLUMNS TYPES POSITION
  local COLUMN TYPE FORMAT PAYLOAD RESULT COL
  local DATA COLUMN_LIST CREATED=0

  # Récupération des champs existants
  FIELDS=$(lodex --fail-with-body "$API/field") || return 1

  jq -e 'type == "array"' <<< "$FIELDS" >/dev/null || {
    echo "Réponse invalide lors de la récupération des champs."
    return 1
  }

  # Récupération de toutes les colonnes
  DATASET_COLUMNS=$(lodex --fail-with-body "$API/dataset/columns") || return 1

  jq -e '.columns | type == "array"' <<< "$DATASET_COLUMNS" >/dev/null || {
    echo "Réponse invalide lors de la récupération des colonnes."
    return 1
  }

  # Détection des types réels sur un échantillon
  echo "Analyse des $SAMPLE premiers documents..."

  DATA=$(lodex --fail-with-body "$API/dataset?limit=$SAMPLE") || return 1

  jq -e '.datas | type == "array"' <<< "$DATA" >/dev/null || {
    echo "Réponse invalide lors de la récupération des données."
    return 1
  }

  TYPES=$(printf '%s\n' "$DATA" | jq "$(lodex-jq-type-definition)"'
    .datas
    | map(to_entries)
    | flatten(1)
    | group_by(.key)
    | map({
        key: .[0].key,
        value: (
          map(.value | lodex_type)
          | unique
          | map(select(. != "null"))
        )
      })
    | from_entries
  ') || return 1


  if [[ "$INTERACTIVE" == true ]]; then

    TYPE_COUNTS=$(printf '%s\n%s\n%s\n' \
      "$TYPES" "$DATASET_COLUMNS" "$FIELDS" | jq -s '
      .[0] as $types
      | .[2] as $fields
      | [
          .[1].columns[].key
          | select(IN(
              "_id", "uri", "lodexStamp",
              "importDateTime", "_lodexPublished"
            ) | not)
          | . as $col
          | select(
              any($fields[]; any(.transformers[]?;
                .operation == "COLUMN" and
                any(.args[]?; .value == $col)
              )) | not
            )
          | ($types[$col] // [])
          | if length == 1 then .[0]
            elif length == 0 then "unknown"
            else "mixed"
            end
        ]
      | group_by(.)
      | map({key: .[0], value: length})
      | from_entries
    ') || return 1

    echo
    if [[ "$(echo "$TYPE_COUNTS" | jq 'length')" == "0" ]]; then
      echo "Aucun nouveau champ à déclarer."
      echo "Toutes les colonnes exploitables sont déjà associées à des champs LODEX."
      return 0
    fi

    echo "Types des colonnes à déclarer :"
    echo "$TYPE_COUNTS" | jq -r '
      to_entries[] | [.key, .value] | @tsv
    ' | column -t -s $'\t'

    NUMBER_COUNT=$(echo "$TYPE_COUNTS" | jq '.number // 0')
    BOOLEAN_COUNT=$(echo "$TYPE_COUNTS" | jq '.boolean // 0')
    STRING_COUNT=$(echo "$TYPE_COUNTS" | jq '.string // 0')

    echo

    if (( NUMBER_COUNT > 0 )); then
      lodex-confirm "Convertir les nombres en chaînes ($NUMBER_COUNT champs) ?" o || return $?

      if [[ "$CONFIRM" == "o" ]]; then
        CONVERT_NUMBER=true
        STRING_COUNT=$((STRING_COUNT + NUMBER_COUNT))
      else
        CONVERT_NUMBER=false
      fi
    fi

    if (( BOOLEAN_COUNT > 0 )); then
      lodex-confirm "Convertir les booléens en chaînes ($BOOLEAN_COUNT champs) ?" o || return $?

      if [[ "$CONFIRM" == "o" ]]; then
        CONVERT_BOOLEAN=true
        STRING_COUNT=$((STRING_COUNT + BOOLEAN_COUNT))
      else
        CONVERT_BOOLEAN=false
      fi
    fi

    if (( STRING_COUNT > 0 )); then

      SELECTED=$(printf '%s\t%s\n' \
        paragraph     "Paragraphe" \
        sentence      "Phrase" \
        title         "Titre" \
        markdown      "Markdown" \
        markdownModal "Markdown en fenêtre modale" \
        code          "Code" \
        none          "Aucun format" \
        | fzf --reverse --height=40% \
          --delimiter=$'\t' --with-nth=2 \
          --prompt="Format des $STRING_COUNT chaînes > "
      ) || return 1

      STRING_FORMAT="${SELECTED%%$'\t'*}"

    fi

    echo
    echo "Configuration retenue :"
    echo "  Conversion des nombres   : $CONVERT_NUMBER"
    echo "  Conversion des booléens  : $CONVERT_BOOLEAN"
    echo "  Format des chaînes       : $STRING_FORMAT"
    echo "  Format des tableaux      : $ARRAY_FORMAT"
    echo

    lodex-confirm "Créer les champs avec cette configuration ?" o || return $?

    if [[ "$CONFIRM" != "o" ]]; then
      echo "Création annulée."
      return 1
    fi

  fi

  POSITION=$(echo "$FIELDS" | jq '([.[].position] | max // 0) + 1') || return 1

  COLUMN_LIST=$(
    echo "$DATASET_COLUMNS" | jq -c '
      .columns[]
      | select(.key | IN(
          "_id",
          "uri",
          "lodexStamp",
          "importDateTime",
          "_lodexPublished"
        ) | not)
    '
  ) || return 1

  if [[ -z "$COLUMN_LIST" ]]; then
    echo "Aucune colonne à déclarer."
    return 0
  fi

  while IFS= read -r COL; do

    COLUMN=$(echo "$COL" | jq -er '.key | strings') || return 1

    # Vérification des champs déjà déclarés
    if echo "$FIELDS" | jq -e --arg col "$COLUMN" '
      any(.[]; any(.transformers[]?;
        .operation == "COLUMN" and
        any(.args[]?; .value == $col)
      ))
    ' > /dev/null; then
      echo "Champ déjà existant : $COLUMN"
      continue
    fi

    # Identification du type réel
    TYPE=$(echo "$TYPES" | jq -r --arg col "$COLUMN" '
      (.[$col] // []) |
      if length == 1 then .[0]
      elif length == 0 then "unknown"
      else "mixed"
      end
    ')

    # Détermination du type final
    FINAL_TYPE="$TYPE"

    if [[ "$TYPE" == "number" && "$CONVERT_NUMBER" == true ]]; then
      FINAL_TYPE="string"
    elif [[ "$TYPE" == "boolean" && "$CONVERT_BOOLEAN" == true ]]; then
      FINAL_TYPE="string"
    fi

    # Sélection du format selon le type final
    case "$FINAL_TYPE" in
      string) FORMAT="$STRING_FORMAT" ;;
      array) FORMAT="$ARRAY_FORMAT" ;;
      number) FORMAT="$NUMBER_FORMAT" ;;
      boolean) FORMAT="$BOOLEAN_FORMAT" ;;
      *) FORMAT="none" ;;
    esac

    # Construction du champ
    PAYLOAD=$(jq -n \
      --arg column "$COLUMN" \
      --arg format "$FORMAT" \
      --arg sourceType "$TYPE" \
      --arg finalType "$FINAL_TYPE" \
      --argjson position "$POSITION" \
      --argjson capitalize "$CAPITALIZE" '
      {
        internalName: (
          $column + " (" + $finalType + ")"
        ),
        label: (
          if $capitalize then
            $column
            | gsub("(?<a>[a-z0-9])(?<b>[A-Z])"; "\(.a) \(.b)")
            | gsub("(?<a>[A-Z])(?<b>[A-Z][a-z])"; "\(.a) \(.b)")
            | gsub("[_-]+"; " ")
            | split(" ")
            | map(select(length > 0))
            | map((.[0:1] | ascii_upcase) + .[1:])
            | join(" ")
          else
            $column
          end
        ),
        scope: "collection",
        internalScopes: ["document"],
        display: true,
        position: $position,
        transformers: [{
          operation: "COLUMN",
          args: [{
            name: "column",
            type: "column",
            value: $column
          }]
        }]
      }
      | if $sourceType != $finalType and $finalType == "string" then
          .transformers += [{
            operation: "STRING",
            args: []
          }]
        else .
        end
      | if $format == "paragraph" then
          .format = {
            name: "paragraph",
            args: {
              paragraphWidth: "100%"
            }
          }
        elif $format == "sentence" then
          .format = {
            name: "sentence",
            args: {
              prefix: "",
              suffix: ""
            }
          }
        elif $format == "title" then
          .format = {
            name: "title",
            args: {
              level: 1,
              colors: "#000000"
            }
          }
        elif $format == "markdownModal" then
          .format = {
            name: "markdownModal",
            args: {
              type: "text",
              label: "",
              fullScreen: false,
              maxWidth: "sm"
            }
          }
        elif $format == "code" then
          .format = {
            name: "code",
            args: {
              languageToHighlight: ""
            }
          }
        elif $format == "list" then
          .format = {
            name: "list",
            args: {
              type: "unordered",
              bullet: "◉",
              subFormat: "none",
              subFormatOptions: {}
            }
          }
        elif $format != "none" then
          .format = {
            name: $format,
            args: {}
          }
        else .
        end
    ') || return 1

    # Création du champ
    RESULT=$(lodex --fail-with-body \
      -X POST "$API/field" -d "$PAYLOAD") || {
        echo "Erreur lors de la création : $COLUMN"
        echo "$RESULT"
        return 1
    }

    if ! jq -e '
      type == "object" and
      (._id | type == "string" and length > 0)
    ' <<< "$RESULT" >/dev/null; then
      echo "Réponse inattendue lors de la création : $COLUMN"
      echo "$CREATED champ(s) créé(s) et confirmé(s) avant cette erreur."
      return 1
    fi

    CREATED=$((CREATED + 1))

    if [[ "$TYPE" != "$FINAL_TYPE" ]]; then
      echo "Création : $COLUMN ($TYPE → $FINAL_TYPE → $FORMAT)"
    else
      echo "Création : $COLUMN ($TYPE → $FORMAT)"
    fi

    POSITION=$((POSITION + 1))

  done <<< "$COLUMN_LIST"

  echo
  lodex-success "Déclaration terminée : $CREATED champ(s) créé(s)."
}


lodex-status() {

  lodex-require-session || return 1

  local PROGRESS DATA

  PROGRESS=$(lodex --fail-with-body "$API/progress") || return 1

  DATA=$(lodex --fail-with-body "$API/dataset?limit=1") || return 1

  echo "Instance : $INSTANCE"
  echo

  jq -e '
    if type == "object" and (.status | type == "string") then
      {
        statut: .status,
        traitement: .type,
        progression: .progress,
        cible: .target,
        erreur: .error
      }
    else
      error("Réponse de progression invalide")
    end
  ' <<< "$PROGRESS" || return 1

  jq -e '
    if type == "object" and (.count | type == "number") then
      {documents: .count}
    else
      error("Réponse du jeu de données invalide")
    end
  ' <<< "$DATA" || return 1

}

lodex-set-single-syndication() {

  local FIELDS SELECTED FIELD_ID LABEL CURRENT
  local SYNDICATION OVERVIEW ROLE CONFIRM
  local EXISTING PAYLOAD

  # Récupération des champs
  FIELDS=$(lodex --fail-with-body "$API/field") || return 1

  # Sélection du champ avec sa syndication actuelle
  SELECTED=$(echo "$FIELDS" | jq -r '
    .[]
    | select(.scope == "collection" and .name != "uri")
    | [
        ._id,
        .label,
        (.overview // 0),
        (
          (.overview // 0) as $o
          | if $o == 1 then "Titre"
            elif $o == 6 then "Sous-titre"
            elif $o == 2 then "Description"
            elif $o == 3 then "Détail 1"
            elif $o == 4 then "Détail 2"
            elif $o == 0 then "Aucune"
            else "Autre syndication"
            end
        )
      ]
    | @tsv
  ' | fzf \
    --reverse \
    --height=60% \
    --delimiter=$'\t' \
    --with-nth=2,4 \
    --prompt="Champ à syndiquer > ")

  [[ -z "$SELECTED" ]] && return 1

  IFS=$'\t' read -r FIELD_ID LABEL CURRENT _ <<< "$SELECTED"

  # Sélection de la syndication
  SYNDICATION=$(printf '%s\n' \
    "1 - Titre" \
    "6 - Sous-titre" \
    "2 - Description" \
    "3 - Détail 1" \
    "4 - Détail 2" \
    "0 - Aucune syndication" |
    fzf \
      --reverse \
      --height=40% \
      --prompt="Syndication > ")

  [[ -z "$SYNDICATION" ]] && return 1

  OVERVIEW="${SYNDICATION%% - *}"
  ROLE="${SYNDICATION#* - }"

  # Vérification d'une éventuelle syndication existante
  if [[ "$OVERVIEW" != "0" ]]; then

    EXISTING=$(echo "$FIELDS" | jq -r \
      --argjson overview "$OVERVIEW" \
      --arg id "$FIELD_ID" '
        .[]
        | select(.overview == $overview and ._id != $id)
        | .label
      ')

    if [[ -n "$EXISTING" ]]; then
      echo
      echo "Attention : cette syndication est déjà attribuée à :"
      echo "$EXISTING"
      echo "Elle sera réattribuée au champ $LABEL."
    fi

  fi

  echo
  lodex-confirm "Confirmer ?" n

  [[ "$CONFIRM" =~ ^[oO]$ ]] || return 1

  # Retrait ou attribution de la syndication
  if [[ "$OVERVIEW" == "0" ]]; then

    case "$CURRENT" in
      1|2|3|4|6) ;;
      *)
        echo "Syndication hors périmètre."
        return 1
        ;;
    esac

    PAYLOAD=$(jq -n \
      --argjson overview "$CURRENT" \
      '{overview: $overview}')

  else

    PAYLOAD=$(jq -n \
      --arg id "$FIELD_ID" \
      --argjson overview "$OVERVIEW" \
      '{_id: $id, overview: $overview}')

  fi

  lodex --fail-with-body \
    -X PATCH "$API/field/overview" \
    -d "$PAYLOAD" > /dev/null || return 1

  echo "✓ $LABEL : $ROLE"

}

lodex-configure-fields() {

  local PROPERTY="$1"
  local FIELDS SELECTED ACTION ENABLED
  local FIELD_ID LABEL STATE PAYLOAD RESULT CONFIRM
  local IDS LABEL_ACTION COUNT=0

  case "$PROPERTY" in
    isFacet) LABEL_ACTION="Facettes" ;;
    searchable) LABEL_ACTION="Recherche" ;;
    *) return 1 ;;
  esac

  FIELDS=$(lodex --fail-with-body "$API/field") || return 1

  # Sélection multiple des champs
  SELECTED=$(echo "$FIELDS" | jq -r \
    --arg property "$PROPERTY" '
      .[]
      | select(.scope == "collection" and .name != "uri")
      | [
          ._id,
          .label,
          (if .[$property] == true
            then "[Activé]"
            else "[Désactivé]"
            end)
        ]
      | @tsv
    ' | fzf \
      --multi \
      --reverse \
      --height=60% \
      --delimiter=$'\t' \
      --with-nth=2,3 \
      --prompt="$LABEL_ACTION > " \
      --header="TAB : sélectionner | Entrée : valider")

  [[ -z "$SELECTED" ]] && return 1

  # Choix de l'action
  ACTION=$(printf '%s\n' \
    "Activer" \
    "Désactiver" |
    fzf --reverse --height=30% --prompt="Action > ")

  case "$ACTION" in
    Activer) ENABLED=true ;;
    Désactiver) ENABLED=false ;;
    *) return 1 ;;
  esac

  # Récapitulatif
  echo
  echo "Instance : $INSTANCE"
  echo "Fonction : $LABEL_ACTION"
  echo "Action   : $ACTION"
  echo
  echo "Champs sélectionnés :"

  while IFS=$'\t' read -r FIELD_ID LABEL STATE; do
    echo " - $LABEL $STATE"
  done <<< "$SELECTED"

  echo
  lodex-confirm "Confirmer ?" n

  [[ "$CONFIRM" =~ ^[oO]$ ]] || return 1

  # Traitement des facettes
  if [[ "$PROPERTY" == "isFacet" ]]; then

    while IFS=$'\t' read -r FIELD_ID LABEL STATE; do

      PAYLOAD=$(echo "$FIELDS" | jq \
        --arg id "$FIELD_ID" \
        --argjson enabled "$ENABLED" '
          .[]
          | select(._id == $id)
          | .isFacet = $enabled
          | .internalScopes = (
              ((.internalScopes // [])
                | map(select(. != "facet")))
              + (if .isFacet then ["facet"] else [] end)
              | unique
            )
        ')

      RESULT=$(lodex --fail-with-body \
        -X PATCH "$API/field/$FIELD_ID" \
        -d "$PAYLOAD") || {
          echo "Erreur : $LABEL"
          echo "$RESULT"
          return 1
        }

      echo "✓ $LABEL : $ACTION"
      COUNT=$((COUNT + 1))

    done <<< "$SELECTED"

  # Traitement de la recherche
  elif [[ "$PROPERTY" == "searchable" ]]; then

    IDS=$(echo "$SELECTED" |
      cut -f1 |
      jq -R . |
      jq -s .)

    PAYLOAD=$(echo "$FIELDS" | jq \
      --argjson ids "$IDS" \
      --argjson enabled "$ENABLED" '
        map(
          ._id as $id
          | if ($ids | index($id)) != null
            then .searchable = $enabled
            else .
            end
        )
        | map(
            select(.searchable == true)
            | {_id: ._id}
          )
      ')

    RESULT=$(lodex --fail-with-body \
      -X PATCH "$API/field/searchable" \
      -d "$PAYLOAD") || {
        echo "Erreur lors de la configuration."
        echo "$RESULT"
        return 1
      }

    while IFS=$'\t' read -r FIELD_ID LABEL STATE; do
      echo "✓ $LABEL : $ACTION"
      COUNT=$((COUNT + 1))
    done <<< "$SELECTED"

  fi

  echo
  echo "$COUNT champ(s) traité(s)."

}


# Configuration des facettes
lodex-set-facets() {

  local ACTION

  ACTION=$(printf '%s\n' \
    "Activer ou désactiver certains champs" \
    "Redéfinir toutes les facettes" |
    fzf --reverse --height=30% \
        --prompt="Facettes > "
  ) || return 0

  case "$ACTION" in

    "Activer ou désactiver certains champs")
      lodex-configure-fields isFacet
      ;;

    "Redéfinir toutes les facettes")
      lodex-wizard-select-fields isFacet
      ;;

  esac

}


# Configuration de la recherche
lodex-set-searchable() {

  local ACTION

  ACTION=$(printf '%s\n' \
    "Activer ou désactiver certains champs" \
    "Redéfinir tous les champs de recherche" |
    fzf --reverse --height=30% \
        --prompt="Recherche > "
  ) || return 0

  case "$ACTION" in

    "Activer ou désactiver certains champs")
      lodex-configure-fields searchable
      ;;

    "Redéfinir tous les champs de recherche")
      lodex-wizard-select-fields searchable
      ;;

  esac

}


# Consultation de la configuration des champs
lodex-list-fields() {

  lodex --fail-with-body "$API/field" | jq -r '
    ["Champ", "Facette", "Recherche"],
    (
      .[]
      | select(.scope == "collection" and .name != "uri")
      | [
          .label,
          (if .isFacet == true then "Oui" else "Non" end),
          (if .searchable == true then "Oui" else "Non" end)
        ]
    )
    | @tsv
  ' | column -t -s $'\t'

}

lodex-create-chart() {

  local FIELDS ELIGIBLE OPTIONS CHOICE FORMAT ROUTINE
  local SELECTED FIRST SECOND SOURCE SOURCE2 LABEL LABEL2
  local MAX_SIZE DEFAULT_MAX ORDER_BY DIRECTION
  local TITLE_TEMPLATE TITLE DEFAULT_TITLE
  local POSITION PAYLOAD RESULT CONFIRM
  local COUNT=0

  # Choix du graphique

  CHOICE=$(printf '%s\n' \
    "Diagramme en barres" \
    "Diagramme circulaire" \
    "Graphe à bulles" \
    "Diagramme radar" \
    "Carte de chaleur" \
    "Graphe de réseau" |
    fzf --reverse --height=40% \
        --prompt="Type de graphique > ") || return 1

  ROUTINE="distinct-by"
  DEFAULT_MAX=20

  case "$CHOICE" in

    "Diagramme en barres")
      FORMAT="globalBarchart"
      DEFAULT_TITLE="Répartition par {label}"
      ;;

    "Diagramme circulaire")
      FORMAT="globalPiechart"
      DEFAULT_TITLE="Répartition par {label}"
      ;;

    "Graphe à bulles")
      FORMAT="bubbleChart"
      DEFAULT_TITLE="Répartition par {label}"
      ;;

    "Diagramme radar")
      FORMAT="globalRadarchart"
      DEFAULT_TITLE="Répartition par {label}"
      DEFAULT_MAX=5
      ;;

    "Carte de chaleur")
      FORMAT="heatmap"
      ROUTINE="cross-by"
      DEFAULT_TITLE="Croisement : {label} / {label2}"
      ;;

    "Graphe de réseau")
      FORMAT="network"
      ROUTINE="cross-by"
      DEFAULT_TITLE="Réseau : {label} / {label2}"
      ;;

    *)
      return 1
      ;;

  esac

  # Récupération des champs compatibles

  FIELDS=$(lodex --fail-with-body "$API/field") || return 1

  ELIGIBLE=$(lodex-detect-types) || return 1

  OPTIONS=$(echo "$ELIGIBLE" | jq -r '
    .[]
    | select(
        .detectedType == "string"
        or .detectedType == "array"
        or .detectedType == "number"
      )
    | [.name, .label]
    | @tsv
  ') || return 1

  if [[ -z "$OPTIONS" ]]; then
    echo "Aucun champ compatible avec les graphiques."
    return 1
  fi

  # Sélection des champs

  if [[ "$ROUTINE" == "distinct-by" ]]; then

    SELECTED=$(printf '%s\n' "$OPTIONS" |
      fzf --multi --reverse --height=60% \
          --delimiter=$'\t' --with-nth=2.. \
          --prompt="Champs sources > " \
          --header="TAB : sélectionner | Entrée : valider"
    ) || return 1

  else

    FIRST=$(printf '%s\n' "$OPTIONS" |
      fzf --reverse --height=60% \
          --delimiter=$'\t' --with-nth=2.. \
          --prompt="Premier champ > "
    ) || return 1

    SECOND=$(printf '%s\n' "$OPTIONS" |
      fzf --reverse --height=60% \
          --delimiter=$'\t' --with-nth=2.. \
          --prompt="Second champ > "
    ) || return 1

    SELECTED="$FIRST"

    IFS=$'\t' read -r SOURCE2 LABEL2 <<< "$SECOND"

  fi

  [[ -z "$SELECTED" ]] && return 1

  # Paramètres communs

  read -e -i "$DEFAULT_TITLE" \
    -p "Modèle d'intitulé : " TITLE_TEMPLATE || return 1

  read -e -i "$DEFAULT_MAX" \
    -p "Nombre maximal de valeurs : " MAX_SIZE || return 1

  if [[ ! "$MAX_SIZE" =~ ^[1-9][0-9]*$ ]]; then
    echo "Nombre maximal invalide."
    return 1
  fi

  ORDER_BY=$(printf '%s\n' \
    "value/desc" \
    "value/asc" \
    "key/asc" \
    "key/desc" |
    fzf --reverse --prompt="Ordre de tri > "
  ) || return 1

  DIRECTION="horizontal"

  if [[ "$FORMAT" == "globalBarchart" ]]; then

    DIRECTION=$(printf '%s\n' \
      "horizontal" \
      "vertical" |
      fzf --reverse --prompt="Orientation > "
    ) || return 1

  fi

  # Récapitulatif

  echo
  echo "Instance       : $INSTANCE"
  echo "Graphique      : $CHOICE"
  echo "Format         : $FORMAT"
  echo "Routine        : $ROUTINE"
  echo "Nombre maximal : $MAX_SIZE"
  echo "Tri            : $ORDER_BY"

  if [[ "$FORMAT" == "globalBarchart" ]]; then
    echo "Orientation    : $DIRECTION"
  fi

  echo
  echo "Graphiques à créer :"

  while IFS=$'\t' read -r SOURCE LABEL; do

    TITLE="${TITLE_TEMPLATE//\{label\}/$LABEL}"
    TITLE="${TITLE//\{label2\}/${LABEL2:-}}"

    echo " - $TITLE"

  done <<< "$SELECTED"

  echo

  lodex-confirm "Confirmer la création ?" n || return $?

  if [[ ! "$CONFIRM" =~ ^[oO]$ ]]; then
    echo "Création annulée."
    return 1
  fi

  POSITION=$(echo "$FIELDS" |
    jq '([.[].position] | max // 0) + 1'
  ) || return 1

  # Création des graphiques

  while IFS=$'\t' read -r SOURCE LABEL; do

    TITLE="${TITLE_TEMPLATE//\{label\}/$LABEL}"
    TITLE="${TITLE//\{label2\}/${LABEL2:-}}"

    local ROUTINE_URL

    ROUTINE_URL="/api/run/$ROUTINE/$SOURCE"

    if [[ "$ROUTINE" == "cross-by" ]]; then
      ROUTINE_URL="$ROUTINE_URL/$SOURCE2/"
    fi

    # Éviter les doublons

    if echo "$FIELDS" | jq -e \
      --arg title "$TITLE" \
      --arg format "$FORMAT" \
      --arg routine "$ROUTINE_URL" '
        any(.[];
          .scope == "graphic"
          and .label == $title
          and .format.name == $format
          and any(.transformers[]?.args[]?;
            .value == $routine
          )
        )
      ' > /dev/null; then

      echo "Graphique déjà existant : $TITLE"
      continue

    fi

    # Construction du JSON

    PAYLOAD=$(jq -n \
      --arg title "$TITLE" \
      --arg format "$FORMAT" \
      --arg routine "$ROUTINE_URL" \
      --arg order "$ORDER_BY" \
      --arg direction "$DIRECTION" \
      --argjson position "$POSITION" \
      --argjson maxSize "$MAX_SIZE" '

      "#d7191c #fdae61 #ffffbf #abdda4 #2b83ba" as $multi
      | "#2b83ba" as $mono

      | {
          params: {
            maxSize: $maxSize,
            orderBy: $order
          }
        } as $common

      | (
          if $format == "globalBarchart" then

            {
              advancedMode: false,
              advancedModeSpec: null,
              colors: $multi,
              fieldToFilter: null,
              axisRoundValue: true,
              diagonalCategoryAxis: false,
              diagonalValueAxis: false,
              direction: $direction,
              scale: "linear",
              tooltip: false,
              tooltipCategory: "Category",
              tooltipValue: "Value",
              labels: true,
              labelOverlap: false,
              barSize: 20,
              aspectRatio: "16 / 6"
            }

          elif $format == "globalPiechart" then

            {
              advancedMode: false,
              advancedModeSpec: null,
              colors: $multi,
              tooltip: false,
              tooltipCategory: "Category",
              tooltipValue: "Value",
              labels: false,
              aspectRatio: "8 / 5"
            }

          elif $format == "bubbleChart" then

            {
              fieldToFilter: null,
              diameter: 500,
              colors: $multi
            }

          elif $format == "globalRadarchart" then

            {
              advancedMode: false,
              advancedModeSpec: null,
              colors: $mono,
              axisRoundValue: true,
              scale: "linear",
              tooltip: false,
              tooltipCategory: "Category",
              tooltipValue: "Value",
              aspectRatio: "8 / 5"
            }

          elif $format == "heatmap" then

            {
              advancedMode: false,
              advancedModeSpec: null,
              colorScheme: [
                "#fff7ec",
                "#fee8c8",
                "#fdd49e",
                "#fdbb84",
                "#fc8d59",
                "#ef6548",
                "#d7301f",
                "#b30000",
                "#7f0000"
              ],
              flipAxis: false,
              tooltip: false,
              tooltipSource: "Source",
              tooltipTarget: "Target",
              tooltipWeight: "Weight",
              aspectRatio: "1 / 1",
              fieldToFilter: null
            }

          elif $format == "network" then

            {
              displayWeighted: true,
              equalWeights: false,
              displayDifferentShape: false,
              zoomAdjustNodeSize: false,
              minRadius: 1,
              maxRadius: 20,
              colors: $mono,
              fieldToFilter: null,
              secondFieldToFilter: null
            }

          else
            error("Format inconnu")
          end

        ) as $specific

      | {
          label: $title,
          display: true,
          searchable: false,
          scope: "graphic",
          internalScopes: ["chart"],
          position: $position,
          overview: 0,
          classes: [],

          transformers: [{
            operation: "ROUTINE",
            args: [{
              name: "value",
              type: "string",
              value: $routine
            }]
          }],

          format: {
            name: $format,
            args: ($common + $specific)
          },

          composedOf: {
            isComposedOf: false,
            fields: []
          },

          annotationFormat: "text",
          annotationFormatListOptions: [],
          annotationFormatListKind: "single",
          annotationFormatListSupportsNewValues: false
        }

    ') || return 1

    RESULT=$(lodex --fail-with-body \
      -X POST "$API/field" \
      -d "$PAYLOAD"
    ) || {
      echo "Erreur : $TITLE"
      echo "$RESULT"
      echo "$COUNT graphique(s) créé(s) avant cette erreur."
      return 1
    }

    FIELDS=$(echo "$FIELDS" |
      jq --argjson field "$RESULT" '. + [$field]'
    ) || return 1

    echo "✓ $TITLE"

    POSITION=$((POSITION + 1))
    COUNT=$((COUNT + 1))

  done <<< "$SELECTED"

  echo
  echo "$COUNT graphique(s) créé(s) avec succès."

}

lodex-publish() {

  lodex-require-session || return 1

  local RESULT CONFIRM

  echo "Instance : $INSTANCE"

  lodex-confirm "Confirmer la publication ?" n || return $?

  [[ "$CONFIRM" =~ ^[oO]$ ]] || return 1

  RESULT=$(lodex --fail-with-body \
    -X POST "$API/publish") || {
      echo "Erreur lors de la publication."
      echo "$RESULT"
      return 1
    }

  if ! jq -e '.status == "publishing"' <<< "$RESULT" >/dev/null; then
    echo "Impossible de confirmer le lancement de la publication."
    echo "$RESULT"
    return 1
  fi

  echo "✓ Demande de publication envoyée."

}


# Détection des types des champs
lodex-detect-types() {

  local DATA FIELDS

  DATA=$(lodex --fail-with-body \
    "$API/dataset?limit=${1:-100}") || return 1

  FIELDS=$(lodex --fail-with-body \
    "$API/field") || return 1

  printf '%s\n%s\n' "$DATA" "$FIELDS" | jq -s "$(lodex-jq-type-definition)"'

    .[0] as $data
    | .[1] as $fields
    | (
      $data.datas
      | map(to_entries)
      | flatten(1)
      | group_by(.key)
      | map({
          key: .[0].key,
          value: (
            map(.value | lodex_type)
            | unique
            | map(select(. != "null"))
          )
        })
      | from_entries
    ) as $types

    | $fields
    | map(
        select(.scope == "collection" and .name != "uri")
        | (
            [.transformers[]?
              | select(.operation == "COLUMN")
              | .args[]?
              | select(.name == "column")
              | .value
            ][0]
          ) as $column

        | ($types[$column // ""] // []) as $t

        | (
            if ($t | length) == 1 then $t[0]
            elif ($t | length) == 0 then "unknown"
            else "mixed"
            end
          ) as $sourceType

        | ([.transformers[]?.operation]) as $operations

        | . + {
            sourceType: $sourceType,
            detectedType: (
              if $operations == ["COLUMN", "STRING"]
                and ($sourceType == "number"
                  or $sourceType == "boolean"
                  or $sourceType == "string")
              then "string"
              elif $operations == ["COLUMN"]
              then $sourceType
              else "unknown"
              end
            )
          }
      )
  '
}


# Syndications du professeur
lodex-wizard-syndication() {

  local FIELDS OPTIONS SELECTED
  local ROLE OVERVIEW FIELD_ID LABEL
  local CHOICES='[]'
  local PAYLOAD CONFIRM CURRENT

  FIELDS=$(lodex-detect-types) || return 1

  echo "Donnons une identité à vos ressources !"
  echo "Seuls les champs textuels sont proposés."
  echo "Échap : annuler toute cette étape."
  echo

  for OVERVIEW in 1 6 2 3 4; do

    case "$OVERVIEW" in
      1) ROLE="Titre" ;;
      6) ROLE="Sous-titre" ;;
      2) ROLE="Description" ;;
      3) ROLE="Détail 1" ;;
      4) ROLE="Détail 2" ;;
    esac

    OPTIONS=$(echo "$FIELDS" | jq -r \
      --argjson choices "$CHOICES" \
      --argjson overview "$OVERVIEW" '

      ($choices | map(.id)) as $used |

      ["NONE", "Aucun champ"],
      (
        .[]
        | select(.detectedType == "string")
        | select(._id as $id |
            ($used | index($id)) == null)
        | [
            ._id,
            (
              .label +
              if .overview == $overview
              then " [Actuel]"
              else ""
              end
            )
          ]
      )
      | @tsv
    ') || return 1

    SELECTED=$(printf '%s\n' "$OPTIONS" |
      fzf --reverse \
        --height=40% \
        --delimiter=$'\t' \
        --with-nth=2 \
        --prompt="$ROLE > ") || {
          echo "Syndications inchangées."
          return 0
        }

    IFS=$'\t' read -r FIELD_ID LABEL <<< "$SELECTED"

    CHOICES=$(echo "$CHOICES" | jq \
      --arg id "$FIELD_ID" \
      --arg fieldLabel "$LABEL" \
      --arg role "$ROLE" \
      --argjson overview "$OVERVIEW" '
        . + [{
          id: $id,
          "label": $fieldLabel,
          role: $role,
          overview: $overview
        }]
      ') || return 1

  done

  echo
  echo "Syndications proposées :"
  echo

  echo "$CHOICES" | jq -r '
    .[] | [.role, .label] | @tsv
  ' | column -t -s $'\t'

  echo
  lodex-confirm "Appliquer ces syndications ?" n || return $?

  [[ "$CONFIRM" =~ ^[oO]$ ]] || return 0

  # Retrait des anciennes syndications
  for OVERVIEW in 1 6 2 3 4; do

    PAYLOAD=$(jq -n \
      --argjson overview "$OVERVIEW" \
      '{overview: $overview}')

    lodex --fail-with-body \
      -X PATCH "$API/field/overview" \
      -d "$PAYLOAD" > /dev/null || return 1

  done

  # Attribution des nouvelles syndications
  while IFS= read -r CURRENT; do

    PAYLOAD=$(echo "$CURRENT" | jq '
      {_id: .id, overview: .overview}
    ')

    lodex --fail-with-body \
      -X PATCH "$API/field/overview" \
      -d "$PAYLOAD" > /dev/null || return 1

    echo "✓ $(echo "$CURRENT" | jq -r '.role + " : " + .label')"

  done < <(
    echo "$CHOICES" | jq -c '.[] | select(.id != "NONE")'
  )

  echo "Syndications configurées."

}


# Sélection globale des facettes ou de la recherche
lodex-wizard-select-fields() {

  local PROPERTY="$1"
  local FIELDS OPTIONS SELECTED IDS
  local PAYLOAD FIELD FIELD_ID LABEL
  local LABEL_ACTION CONFIRM

  case "$PROPERTY" in

    isFacet)
      LABEL_ACTION="Facettes"
      echo "Aidons vos visiteurs à s'y retrouver !"
      ;;

    searchable)
      LABEL_ACTION="Recherche"
      echo "Faisons en sorte que rien ne leur échappe !"
      ;;

    *)
      return 1
      ;;

  esac

  FIELDS=$(lodex-detect-types) || return 1

  OPTIONS=$(echo "$FIELDS" | jq -r \
    --arg property "$PROPERTY" '

    ["NONE", "Aucun champ", ""],
    (
      .[]
      | select(
          .detectedType == "string" or
          .detectedType == "array" or .detectedType == "number"
        )
      | [
          ._id,
          .label,
          (
            if .[$property] == true
            then "[Actif]"
            else ""
            end
          )
        ]
    )
    | @tsv
  ') || return 1

  SELECTED=$(printf '%s\n' "$OPTIONS" |
    fzf --multi \
      --reverse \
      --height=60% \
      --delimiter=$'\t' \
      --with-nth=2,3 \
      --prompt="$LABEL_ACTION > " \
      --header="TAB : sélectionner | Entrée : valider | Échap : passer"
  ) || {
    echo "Configuration inchangée."
    return 0
  }

  IDS=$(printf '%s\n' "$SELECTED" |
    cut -f1 | jq -R . | jq -s .) || return 1

  if echo "$IDS" | jq -e 'index("NONE") != null' > /dev/null; then

    if [[ $(echo "$IDS" | jq 'length') != 1 ]]; then
      echo "Sélection incompatible : Aucun champ et d'autres champs."
      return 1
    fi

    IDS='[]'

  fi

  echo
  echo "$LABEL_ACTION : configuration proposée"

  if [[ "$IDS" == "[]" ]]; then
    echo "Aucun champ actif."
  else
    printf '%s\n' "$SELECTED" | cut -f2
  fi

  echo
  echo "Les champs compatibles non sélectionnés seront désactivés."

  lodex-confirm "Appliquer cette configuration ?" n || return $?

  [[ "$CONFIRM" =~ ^[oO]$ ]] || return 0

  if [[ "$PROPERTY" == "isFacet" ]]; then

    while IFS= read -r FIELD; do

      FIELD_ID=$(echo "$FIELD" | jq -r '._id')
      LABEL=$(echo "$FIELD" | jq -r '.label')

      PAYLOAD=$(echo "$FIELD" | jq \
        --argjson ids "$IDS" '
          ._id as $id
          | .isFacet = (($ids | index($id)) != null)
          | .internalScopes = (
              ((.internalScopes // [])
                | map(select(. != "facet")))
              + (if .isFacet then ["facet"] else [] end)
              | unique
            )
          | del(.detectedType, .sourceType)
        ') || return 1

      lodex --fail-with-body \
        -X PATCH "$API/field/$FIELD_ID" \
        -d "$PAYLOAD" > /dev/null || return 1


    done < <(
      echo "$FIELDS" | jq -c '
        .[]
        | select(
            .detectedType == "string" or
            .detectedType == "array" or .detectedType == "number"
          )
      '
    )

  else

    local ALL_FIELDS

    ALL_FIELDS=$(lodex --fail-with-body "$API/field") || return 1

    PAYLOAD=$(echo "$ALL_FIELDS" | jq \
      --argjson ids "$IDS" \
      --argjson fields "$FIELDS" '

      ($fields | map(
        select(
          .detectedType == "string" or
          .detectedType == "array" or .detectedType == "number"
        ) | ._id
      )) as $allowed

      | map(
          ._id as $id
          | if ($allowed | index($id)) != null
            then .searchable = (($ids | index($id)) != null)
            else .
            end
        )
      | map(select(.searchable == true) | {_id: ._id})
    ') || return 1

    lodex --fail-with-body \
      -X PATCH "$API/field/searchable" \
      -d "$PAYLOAD" > /dev/null || return 1

  fi

  echo
  echo "$LABEL_ACTION : configuration enregistrée"
  echo

  local SUMMARY TOTAL ACTIVE STATE

  SUMMARY=$(echo "$FIELDS" | jq -r --argjson ids "$IDS" '
    .[]
    | select(
        .detectedType == "string" or
        .detectedType == "array" or
        .detectedType == "number"
      )
    | ._id as $id
    | [
        (if ($ids | index($id)) != null
         then "active"
         else "inactive"
         end),
        .label
      ]
    | @tsv
  ') || return 1

  TOTAL=0
  ACTIVE=0

  while IFS=$'\t' read -r STATE LABEL; do

    [[ -z "$STATE" ]] && continue

    TOTAL=$((TOTAL + 1))

    if [[ "$STATE" == "active" ]]; then

      printf '\033[1;32m✓ %s — Activé\033[0m\n' "$LABEL"
      ACTIVE=$((ACTIVE + 1))

    else

      printf '\033[90m– %s — Désactivé\033[0m\n' "$LABEL"

    fi

  done <<< "$SUMMARY"

  echo
  lodex-success "Configuration enregistrée ($ACTIVE champ(s) activé(s) sur $TOTAL)."

}



lodex-step() {

  local NUMBER="$1"
  local TITLE="$2"
  local DESCRIPTION="$3"
  local PROGRESS="${4:-$1}"
  local FILLED EMPTY i

  FILLED=$((PROGRESS * 4))
  EMPTY=$((32 - FILLED))

  echo
  echo

  printf '\033[1;36m'
  printf '%s\n' "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  printf ' ÉTAPE %s/8 — %s\n' "$NUMBER" "$TITLE"

  printf ' '

  for ((i=0; i<FILLED; i++)); do
    printf '█'
  done

  for ((i=0; i<EMPTY; i++)); do
    printf '░'
  done

  printf '\n'
  printf '%s\n' "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  printf '\033[0m'

  echo
  printf '%s\n' "$DESCRIPTION"
  echo

}

lodex-success() {
  printf '\033[1;32m✓ %s\033[0m\n' "$*"
}

lodex-skipped() {
  printf '\033[1;33m↷ %s\033[0m\n' "$*"
}


lodex-set-visibility() {

  local ACTION="${1:-}"
  local FIELDS OPTIONS SELECTED IDS
  local FIELD FIELD_ID LABEL PAYLOAD RESULT
  local DISPLAY CONFIRM
  local COUNT=0

  # Choix de l'action en mode autonome

  if [[ -z "$ACTION" ]]; then

    ACTION=$(printf '%s\n' \
      "Masquer des champs" \
      "Afficher des champs" |
      fzf --reverse --height=30% \
          --prompt="Visibilité > "
    ) || return 0

    case "$ACTION" in
      "Masquer des champs") ACTION="hide" ;;
      "Afficher des champs") ACTION="show" ;;
      *) return 1 ;;
    esac

  fi

  case "$ACTION" in

    hide)
      DISPLAY=false
      echo "Sélectionnez les champs que vous souhaitez masquer."
      ;;

    show)
      DISPLAY=true
      echo "Sélectionnez les champs que vous souhaitez afficher."
      ;;

    *)
      echo "Action inconnue : $ACTION"
      return 1
      ;;

  esac

  # Récupération des champs

  FIELDS=$(lodex --fail-with-body "$API/field") || return 1

  OPTIONS=$(echo "$FIELDS" | jq -r \
    --argjson display "$DISPLAY" '
      .[]
      | select(.scope == "collection" and .name != "uri")
      | select((.display != false) != $display)
      | [._id, .label]
      | @tsv
  ') || return 1

  if [[ -z "$OPTIONS" ]]; then
    echo "Aucun champ concerné."
    return 0
  fi

  # Sélection multiple

  SELECTED=$(printf '%s\n' "$OPTIONS" |
    fzf --multi --reverse --height=60% \
        --delimiter=$'\t' --with-nth=2.. \
        --prompt="Champs > " \
        --header="TAB : sélectionner | Entrée : valider | Échap : passer"
  ) || {
    lodex-skipped "Visibilité inchangée."
    return 0
  }

  [[ -z "$SELECTED" ]] && return 0

  IDS=$(printf '%s\n' "$SELECTED" |
    cut -f1 | jq -R . | jq -s .
  ) || return 1

  # Récapitulatif

  echo

  if [[ "$ACTION" == "hide" ]]; then
    echo "Champs à masquer :"
  else
    echo "Champs à afficher :"
  fi

  printf '%s\n' "$SELECTED" | cut -f2

  echo
  echo "Les autres champs resteront inchangés."

  lodex-confirm "Appliquer cette configuration ?" n || return $?

  if [[ ! "$CONFIRM" =~ ^[oO]$ ]]; then
    lodex-skipped "Visibilité inchangée."
    return 0
  fi

  # Modification des champs sélectionnés

  local FIELD_LIST

  FIELD_LIST=$(echo "$FIELDS" | jq -c \
    --argjson ids "$IDS" '
      .[]
      | ._id as $id
      | select(($ids | index($id)) != null)
  ') || return 1

  [[ -z "$FIELD_LIST" ]] && return 1

  while IFS= read -r FIELD; do

    FIELD_ID=$(echo "$FIELD" | jq -r '._id')
    LABEL=$(echo "$FIELD" | jq -r '.label')

    PAYLOAD=$(echo "$FIELD" | jq \
      --argjson display "$DISPLAY" '
        .display = $display
    ') || return 1

    RESULT=$(lodex --fail-with-body \
      -X PATCH "$API/field/$FIELD_ID" \
      -d "$PAYLOAD"
    ) || {
      echo "Erreur : $LABEL"
      echo "$RESULT"
      echo "$COUNT champ(s) modifié(s) avant cette erreur."
      return 1
    }

    if [[ "$ACTION" == "hide" ]]; then
      lodex-success "$LABEL : masqué"
    else
      lodex-success "$LABEL : visible"
    fi

    COUNT=$((COUNT + 1))

  done <<< "$FIELD_LIST"

  echo
  lodex-success "$COUNT champ(s) modifié(s)."

}

lodex-guided() {

  local CONFIRM
  local CHART_CREATED=false
  local LODEX_GUIDED=true
  local RC



  echo
  echo "API      : $API"
  echo "Instance : $INSTANCE"
  echo

  lodex-confirm "Continuer sur cette instance ?" n || return $?

  if [[ ! "$CONFIRM" =~ ^[oO]$ ]]; then
    echo "Assistant annulé."
    return 1
  fi

  # Étapes 1 et 2 : import et loader

  lodex-step "1-2" \
    "IMPORT DES DONNÉES ET CHOIX DU LOADER" \
    "Commençons par récupérer vos précieuses données !" \
    2

  lodex-confirm "Importer des données ?" o || return $?

  if [[ "$CONFIRM" =~ ^[oO]$ ]]; then

    lodex-import || return $?

    lodex-success "Import des données terminé."

  else

    lodex-skipped "Import des données ignoré."

  fi

  # Étape 3 : création des champs

  lodex-step 3 \
    "CRÉATION ET VISIBILITÉ DES CHAMPS" \
    "Transformons vos colonnes en champs LODEX."

  lodex-confirm "Créer automatiquement les champs ?" o || return $?

  if [[ "$CONFIRM" =~ ^[oO]$ ]]; then

    lodex-create-fields --auto --capitalize --interactive || return $?

    lodex-success "Déclaration des champs terminée."

  else

    lodex-skipped "Création des champs ignorée."

  fi


  # Configuration de la visibilité

  echo
  printf '\033[1;36m%s\033[0m\n' "Visibilité des champs"
  echo
  echo "Par défaut, tous les champs nouvellement créés"
  echo "sont visibles sur les pages des ressources."
  echo
  echo "Vous pouvez sélectionner les champs à masquer."
  echo

  lodex-confirm "Masquer certains champs ?" n || return $?

  if [[ "$CONFIRM" =~ ^[oO]$ ]]; then

    lodex-set-visibility hide || return $?

  else

    lodex-skipped "Visibilité inchangée."

  fi

  # Étape 4 : syndication

  lodex-step 4 \
    "SYNDICATION DES CHAMPS" \
    "Donnons une identité à vos ressources."

  lodex-wizard-syndication || return $?

  # Étape 5 : facettes

  lodex-step 5 \
    "CONFIGURATION DES FACETTES" \
    "Choisissons les filtres de votre futur site."

  lodex-wizard-select-fields isFacet || return $?

  # Étape 6 : recherche

  lodex-step 6 \
    "CONFIGURATION DE LA RECHERCHE" \
    "Choisissons les champs dans lesquels effectuer les recherches."

  lodex-wizard-select-fields searchable || return $?

  # Étape 7 : graphiques

  lodex-step 7 \
    "CRÉATION DES GRAPHIQUES" \
    "Il est temps de faire parler vos données !"

  while true; do

    lodex-confirm "Créer des graphiques ?" n || return $?

    [[ "$CONFIRM" =~ ^[oO]$ ]] || break

    if lodex-create-chart; then

      CHART_CREATED=true

    else

      RC=$?

      if [[ "$RC" == 99 ]]; then
        return 99
      fi

    fi

    echo

  done

  if [[ "$CHART_CREATED" == true ]]; then

    lodex-success "Étape de création des graphiques terminée."

  else

    lodex-skipped "Aucune création de graphique confirmée."

  fi

  # Étape 8 : publication

  lodex-step 8 \
    "PUBLICATION DES DONNÉES" \
    "Dernière étape : rendons votre site accessible !"

  lodex-confirm "Publier les données ?" o || return $?

  if [[ "$CONFIRM" =~ ^[oO]$ ]]; then

    lodex-publish || return $?

    lodex-success "Demande de publication envoyée."

  else

    lodex-skipped "Publication ignorée."

  fi

  # Récapitulatif

  echo
  echo

  printf '\033[1;32m'
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "       PARCOURS DE CONFIGURATION TERMINÉ"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  printf '\033[0m'

  echo
  echo "Le professeur a terminé son travail !"
  echo

  lodex-status

  echo
  lodex-list-fields

}

# Confirmation avec contrôle de la réponse
lodex-confirm() {

  local QUESTION="$1"
  local DEFAULT="${2:-n}"
  local ANSWER PROMPT

  if [[ "$DEFAULT" == "o" ]]; then
    PROMPT="[O/n]"
  else
    PROMPT="[o/N]"
  fi

  if [[ "${LODEX_GUIDED:-false}" == true ]]; then
    PROMPT="${PROMPT%]}/q]"
  fi

  while true; do

    if ! read -r -p "$QUESTION $PROMPT " ANSWER; then
      CONFIRM="n"
      return 1
    fi

    case "$ANSWER" in

      o|O)
        CONFIRM="o"
        return 0
        ;;

      n|N)
        CONFIRM="n"
        return 0
        ;;

      q|Q)
        if [[ "${LODEX_GUIDED:-false}" == true ]]; then
          CONFIRM="q"
          return 99
        fi

        echo "Réponse invalide. Veuillez saisir o ou n."
        ;;

      "")
        CONFIRM="$DEFAULT"
        return 0
        ;;

      *)
        if [[ "${LODEX_GUIDED:-false}" == true ]]; then
          echo "Réponse invalide. Veuillez saisir o, n ou q."
        else
          echo "Réponse invalide. Veuillez saisir o ou n."
        fi
        ;;

    esac

  done

}


# Réinitialisation complète de l'instance
lodex-reset() {

  local ANSWER RESULT ERROR

  if [[ -z "${API:-}" || -z "${INSTANCE:-}" || -z "${TOKEN:-}" ]]; then
    echo "Vous devez d'abord vous connecter avec lodex-login."
    return 1
  fi

  echo
  echo "=========================================="
  echo " RÉINITIALISATION DE L'INSTANCE LODEX"
  echo "=========================================="
  echo
  echo "API      : $API"
  echo "Instance : $INSTANCE"
  echo
  echo "ATTENTION : cette action effacera tout."
  echo
  echo " - Données importées et publiées"
  echo " - Champs et syndications"
  echo " - Facettes et recherche"
  echo " - Graphiques"
  echo " - Enrichissements et précalculs"
  echo " - Configuration du modèle"
  echo " - Personnalisation du thème"
  echo
  echo "Cette action est irréversible."
  echo "L'instance elle-même sera conservée."
  echo

  read -r -p "Saisir le nom de l'instance pour confirmer : " ANSWER \
    || return 1

  if [[ "$ANSWER" != "$INSTANCE" ]]; then
    echo "Réinitialisation annulée."
    return 1
  fi

  echo
  echo "Réinitialisation en cours..."

  RESULT=$(lodex --fail-with-body \
    -X DELETE "$API/dataset") || {
      echo "Erreur lors de la requête."
      echo "$RESULT"
      return 1
    }

  if ! printf '%s\n' "$RESULT" |
    jq -e '.status == "success"' > /dev/null; then

    ERROR=$(printf '%s\n' "$RESULT" |
      jq -r '.error // "Erreur inconnue"' 2>/dev/null)

    echo "Échec de la réinitialisation : $ERROR"
    return 1

  fi

  echo "✓ Instance réinitialisée."
  echo
  lodex-status

}




lodex-help() {

  echo

  printf '\033[1;36m'
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "       EL PROFESSOR LODEX — COMMANDES"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  printf '\033[0m'

  echo

  printf '%-28s %s\n' \
    "el-professor-lodex" "Lancer le professeur" \
    "lodex-menu" "Ouvrir le mode libre" \
    "lodex-help" "Afficher cette aide" \
    "lodex-login" "Se connecter à une instance" \
    "lodex-logout" "Fermer la session locale"

  echo
  echo "DONNÉES ET CHAMPS"
  echo

  printf '%-28s %s\n' \
    "lodex-import" "Importer des données" \
    "lodex-create-fields" "Déclarer les champs" \
    "lodex-set-visibility" "Modifier la visibilité" \
    "lodex-list-fields" "Lister les champs" \
    "lodex-detect-types" "Analyser les types des champs"

  echo
  echo "CONFIGURATION DU SITE"
  echo

  printf '%-28s %s\n' \
    "lodex-set-syndication" "Configurer les syndications" \
    "lodex-set-facets" "Modifier les facettes" \
    "lodex-set-searchable" "Modifier la recherche" \
    "lodex-create-chart" "Créer des graphiques"

  echo
  echo "ADMINISTRATION"
  echo

  printf '%-28s %s\n' \
    "lodex-publish" "Publier les données" \
    "lodex-unpublish" "Dépublier les données" \
    "lodex-status" "Consulter l'état de l'instance" \
    "lodex-reset" "Effacer la base de données"

  echo
  echo "EXEMPLES"
  echo

  echo "  lodex-create-fields --auto --capitalize --interactive"
  echo "  lodex-set-visibility hide"
  echo "  lodex-set-visibility show"
  echo "  lodex-detect-types 100"

  echo

}

# ==========================================
# Mode libre
# ==========================================

lodex-menu() {

  local ACTION RC
  local LODEX_GUIDED=false

  if [[ -z "${TOKEN:-}" ||
        -z "${API:-}" ||
        -z "${INSTANCE:-}" ]]; then

    lodex-login || return 1

  fi

  while true; do

    echo

    printf '\033[1;36m'
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "       EL PROFESSOR LODEX — MODE LIBRE"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    printf '\033[0m'

    echo "Instance : $INSTANCE"
    echo "Serveur  : $API"
    echo

    ACTION=$(printf '%s\n' \
      "Importer des données" \
      "Créer automatiquement les champs" \
      "Modifier la visibilité des champs" \
      "Configurer la syndication" \
      "Configurer les facettes" \
      "Configurer la recherche" \
      "Créer des graphiques" \
      "Publier les données" \
      "Dépublier les données" \
      "Lister les champs" \
      "Consulter l'état de l'instance" \
      "Effacer la base de données" \
      "Changer d'instance" \
      "Afficher les commandes disponibles" \
      "Quitter" |
      fzf --reverse \
          --height=70% \
          --prompt="Que souhaitez-vous faire ? > "
    ) || break

    echo
    RC=0

    case "$ACTION" in

      "Importer des données")
        lodex-import || RC=$?
        ;;

      "Créer automatiquement les champs")
        lodex-create-fields \
          --auto --capitalize --interactive || RC=$?
        ;;

      "Modifier la visibilité des champs")
        lodex-set-visibility || RC=$?
        ;;

      "Configurer la syndication")
        lodex-set-syndication || RC=$?
        ;;

      "Configurer les facettes")
        lodex-set-facets || RC=$?
        ;;

      "Configurer la recherche")
        lodex-set-searchable || RC=$?
        ;;

      "Créer des graphiques")
        lodex-create-chart || RC=$?
        ;;

      "Publier les données")
        lodex-publish || RC=$?
        ;;

      "Dépublier les données")
        lodex-unpublish || RC=$?
        ;;

      "Lister les champs")
        lodex-list-fields || RC=$?
        ;;

      "Consulter l'état de l'instance")
        lodex-status || RC=$?
        ;;

      "Effacer la base de données")
        lodex-reset || RC=$?
        ;;

      "Changer d'instance")
        lodex-login || return 1
        ;;

      "Afficher les commandes disponibles")
        lodex-help
        ;;

      "Quitter")
        break
        ;;

    esac

    if (( RC != 0 )); then

      lodex-skipped "Opération interrompue ou en erreur."

    fi

    echo
    read -r -p "Entrée pour revenir au menu..." || break

  done

  echo
  echo "À bientôt ! Le professeur reste à votre disposition."
  echo
  echo "  lodex-menu : revenir au mode libre"
  echo "  lodex-help : afficher les commandes"
  echo

}

# ==========================================
# Nouveau point d'entrée
# ==========================================

el-professor-lodex() {

  local MODE RC
  local LODEX_GUIDED=false

  lodex-welcome

  while true; do

    MODE=$(printf '%s\n' \
      "Parcours guidé — Créer un site LODEX" \
      "Mode libre — Administrer une instance" \
      "Afficher les commandes disponibles" \
      "Quitter" |
      fzf --reverse \
          --height=35% \
          --prompt="Comment souhaitez-vous travailler ? > "
    ) || return 0

    case "$MODE" in

      "Parcours guidé — Créer un site LODEX")

        lodex-login || return 1

        RC=0
        lodex-guided || RC=$?

        echo

        case "$RC" in

          0)
            lodex-success "Parcours guidé terminé."
            ;;

          99)
            lodex-skipped "Parcours guidé interrompu."
            echo
            echo "Les modifications déjà effectuées sont conservées."
            ;;

          *)
            lodex-skipped "Parcours interrompu ou en erreur."
            echo "Les opérations déjà effectuées sont conservées."
            ;;

        esac

        echo
        echo "Vous pouvez poursuivre votre travail sur cette instance."

        lodex-help

        echo "Pour continuer en mode libre : lodex-menu"
        echo

        if [[ "$RC" == 99 ]]; then
          return 0
        fi

        return "$RC"
        ;;

      "Mode libre — Administrer une instance")

        lodex-login || return 1
        lodex-menu
        return $?
        ;;

      "Afficher les commandes disponibles")

        lodex-help

        read -r -p "Entrée pour revenir au menu..." || return 0
        ;;

      "Quitter")

        echo
        echo "À bientôt !"
        return 0
        ;;

    esac

  done

}



lodex-set-syndication() {

  local ACTION

  ACTION=$(printf '%s\n' \
    "Modifier une seule syndication" \
    "Configurer toutes les syndications" |
    fzf --reverse --height=30% \
        --prompt="Syndication > "
  ) || return 0

  case "$ACTION" in

    "Modifier une seule syndication")
      lodex-set-single-syndication
      ;;

    "Configurer toutes les syndications")
      lodex-wizard-syndication
      ;;

  esac

}



lodex-unpublish() {

  local RESULT CONFIRM

  if [[ -z "${API:-}" ||
        -z "${INSTANCE:-}" ||
        -z "${TOKEN:-}" ]]; then

    echo "Vous devez d'abord vous connecter."
    echo "Utilisez la commande lodex-login."
    return 1

  fi

  echo
  echo "Instance : $INSTANCE"
  echo "Serveur  : $API"
  echo

  printf '\033[1;33m'
  echo "Attention : les données ne seront plus publiées."
  printf '\033[0m'

  echo

  lodex-confirm "Confirmer la dépublication ?" n || return $?

  if [[ ! "$CONFIRM" =~ ^[oO]$ ]]; then

    lodex-skipped "Dépublication annulée."
    return 0

  fi

  echo
  echo "Dépublication des données en cours..."

  RESULT=$(lodex --fail-with-body \
    -X DELETE "$API/publish"
  ) || {

    echo "Erreur lors de la dépublication."
    echo "$RESULT"
    return 1

  }

  if ! jq -e '.status == "success"' \
      <<< "$RESULT" >/dev/null; then

    echo "La dépublication a échoué."
    echo "$RESULT"
    return 1

  fi

  echo
  lodex-success "Dépublication terminée avec succès."

}
