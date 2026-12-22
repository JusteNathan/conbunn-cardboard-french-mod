#!/usr/bin/env bash
# Installateur / desinstallateur de la traduction francaise de Conbunn Cardboard (Linux).
# Usage : ./Traduction-Francaise.sh [install|uninstall|status] [--path DOSSIER_DATA]
# Sans argument : menu interactif.
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MOD_DIR="$SCRIPT_DIR/mod"
MOD_FILES=(
  level0
  level1
  sharedassets1.assets
)
GAME_REL="steamapps/common/Conbunn Cardboard/ConbunnCardboard_Data"
BACKUP_NAME="_Backup_FR_Orig"
# Sauvegarde du jeu (Easy Save 3) dans le prefixe Proton, relative a la racine de la bibliotheque Steam.
SAVE_REL="steamapps/compatdata/2004590/pfx/drive_c/users/steamuser/AppData/LocalLow/Keiby/ConbunnCardboard/SaveFile.es3"

say() { printf '%s\n' "$*"; }
err() { printf '%s\n' "$*" >&2; }

is_data_dir() {
  local d="$1"
  [ -d "$d/Managed" ] && [ -f "$d/${MOD_FILES[0]}" ] && [ -f "$d/${MOD_FILES[1]}" ] && [ -f "$d/${MOD_FILES[2]}" ]
}

find_game() {
  local vdf lib cand
  local vdfs=(
    "$HOME/.steam/steam/steamapps/libraryfolders.vdf"
    "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/libraryfolders.vdf"
  )
  for vdf in "${vdfs[@]}"; do
    [ -f "$vdf" ] || continue
    while IFS= read -r lib; do
      cand="$lib/$GAME_REL"
      if [ -n "$lib" ] && is_data_dir "$cand"; then printf '%s\n' "$cand"; return 0; fi
    done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)".*/\1/p' "$vdf")
  done
  local base dir
  for base in /run/media /media /mnt; do
    [ -d "$base" ] || continue
    while IFS= read -r dir; do
      while IFS= read -r lib; do
        cand="$lib/$GAME_REL"
        if is_data_dir "$cand"; then printf '%s\n' "$cand"; return 0; fi
      done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)".*/\1/p' "$dir/libraryfolders.vdf" 2>/dev/null)
      cand="$dir/$GAME_REL"
      if is_data_dir "$cand"; then printf '%s\n' "$cand"; return 0; fi
    done < <(find "$base" -maxdepth 3 -type d -name steamapps 2>/dev/null)
  done
  return 1
}

# Retourne 0 si le jeu tourne.
game_running() {
  pgrep -f 'ConbunnCardboard\.exe' >/dev/null 2>&1
}

check_payload() {
  local f
  for f in "${MOD_FILES[@]}"; do
    if [ ! -f "$MOD_DIR/$f" ]; then
      err "Fichier du mod manquant : $MOD_DIR/$f"
      return 1
    fi
  done
  return 0
}

resolve_data() {
  if [ -n "${1:-}" ]; then
    printf '%s\n' "$1"
    return 0
  fi
  local found
  found="$(find_game)" || return 1
  printf '%s\n' "$found"
}

# Chemin de la sauvegarde du jeu pour ce dossier de donnees (vide si le prefixe Proton n'existe pas).
save_path_for() {
  local data="$1" lib
  lib="$(cd -- "$data/../../../.." 2>/dev/null && pwd)" || return 0
  [ -d "$lib/steamapps/compatdata/2004590" ] || return 0
  printf '%s\n' "$lib/$SAVE_REL"
}

# $1 = chemin de la sauvegarde, $2 = langue cible (2 = francais, 1 = anglais)
# Ne fait rien si le prefixe ou la sauvegarde n'existent pas encore (le jeu les cree au premier lancement).
patch_save() {
  local save="$1" lang="$2" dir
  [ -n "$save" ] || return 0
  dir="$(dirname -- "$save")"
  [ -d "$dir" ] || return 0
  if ! command -v python3 >/dev/null 2>&1; then
    say "python3 introuvable : regle la langue a la main dans Options > Langue (Francais)."
    return 0
  fi
  python3 - "$save" "$lang" <<'PY'
import sys, re, os

save, lang = sys.argv[1], int(sys.argv[2])
exists = os.path.exists(save)
if not exists and lang == 1:
    sys.exit(0)

def default_text():
    return ('{\r\n\t"G_configLanguage" : {\r\n\t\t"__type" : "int",\r\n'
            '\t\t"value" : 2\r\n\t}\r\n}\r\n')

if exists:
    with open(save, 'r', encoding='utf-8-sig', newline='') as fh:
        raw = fh.read()
else:
    raw = default_text()

if exists and lang == 1:
    m = re.search(r'"G_configLanguage"\s*:\s*\{[^}]*?"value"\s*:\s*(\d+)', raw)
    if not m or int(m.group(1)) != 2:
        sys.exit(0)

new, n = re.subn(r'("G_configLanguage"\s*:\s*\{[^}]*?"value"\s*:\s*)(\d+)',
                 lambda m: m.group(1) + str(lang), raw, count=1)
if n == 0 and lang == 2:
    new = '{\r\n\t"G_configLanguage" : {\r\n\t\t"__type" : "int",\r\n\t\t"value" : 2\r\n\t}\r\n}\r\n'

if lang == 2:
    if 'G_firstTimeOpen' in new:
        new = re.sub(r'("G_firstTimeOpen"\s*:\s*\{[^}]*?"value"\s*:\s*)(true|false)',
                     lambda m: m.group(1) + 'false', new, count=1)
    else:
        i = new.rfind('}')
        body = new[:i].rstrip()
        if not body.endswith(','):
            body += ','
        new = (body + '\r\n\t"G_firstTimeOpen" : {\r\n\t\t"__type" : "bool",\r\n'
               '\t\t"value" : false\r\n\t}\r\n}\r\n')

if new != raw:
    if exists and not os.path.exists(save + '.avant-mod'):
        with open(save + '.avant-mod', 'wb') as fh:
            fh.write(raw.encode('utf-8'))
    with open(save, 'wb') as fh:
        fh.write(new.encode('utf-8'))

if lang == 2:
    print("Langue du jeu reglee sur Francais" + (" (sauvegarde d'origine : %s.avant-mod)" % save if exists else ""))
else:
    print("Langue du jeu remise sur English" + (" (sauvegarde d'origine : %s.avant-mod)" % save if exists else ""))
PY
}

do_install() {
  local data="$1" f backup
  check_payload || return 1
  if game_running; then
    err "Le jeu est lance. Ferme Conbunn Cardboard puis relance l'installation."
    return 1
  fi
  if ! is_data_dir "$data"; then
    err "Dossier du jeu invalide : $data"
    err "Attendu : .../Conbunn Cardboard/ConbunnCardboard_Data (avec level0, level1, sharedassets1.assets, Managed)."
    return 1
  fi
  backup="$data/$BACKUP_NAME"
  if [ -d "$backup" ]; then
    for f in "${MOD_FILES[@]}"; do
      if [ ! -f "$backup/$f" ]; then
        err "Sauvegarde d'origine incomplete dans $backup : sauvegarde le fichier manquant ($f) ou repare le jeu dans Steam (Verifier l'integrite des fichiers)."
        return 1
      fi
    done
  else
    mkdir -p "$backup" || { err "Creation du dossier de sauvegarde impossible : $backup"; return 1; }
    for f in "${MOD_FILES[@]}"; do
      cp -p "$data/$f" "$backup/$f" || { err "Sauvegarde impossible : $f"; return 1; }
      if ! cmp -s "$backup/$f" "$data/$f"; then
        err "Verification de la sauvegarde echouee : $f"
        return 1
      fi
    done
  fi
  for f in "${MOD_FILES[@]}"; do
    cp -f "$MOD_DIR/$f" "$data/$f" || { err "Copie impossible : $f"; return 1; }
    if ! cmp -s "$MOD_DIR/$f" "$data/$f"; then
      err "Verification echouee apres copie : $f"
      return 1
    fi
  done
  say "Traduction francaise installee dans : $data"
  say "Fichiers d'origine sauvegardes dans : $backup"
  patch_save "$(save_path_for "$data")" 2
  say "Lance le jeu. S'il n'est pas deja en francais : Options > Langue > Francais (troisieme choix)."
  return 0
}

do_uninstall() {
  local data="$1" f backup restored=0
  if game_running; then
    err "Le jeu est lance. Ferme Conbunn Cardboard puis relance la desinstallation."
    return 1
  fi
  if ! [ -d "$data" ]; then
    err "Dossier introuvable : $data"
    return 1
  fi
  backup="$data/$BACKUP_NAME"
  if ! [ -d "$backup" ]; then
    err "Sauvegarde d'origine introuvable : $backup"
    err "Pour restaurer le jeu : Steam > Conbunn Cardboard > Proprietes > Fichiers installes > Verifier l'integrite des fichiers du jeu."
    return 1
  fi
  for f in "${MOD_FILES[@]}"; do
    if [ ! -f "$backup/$f" ]; then
      err "Fichier d'origine manquant dans la sauvegarde : $backup/$f"
      err "Pour restaurer le jeu : Steam > Conbunn Cardboard > Proprietes > Fichiers installes > Verifier l'integrite des fichiers du jeu."
      return 1
    fi
  done
  for f in "${MOD_FILES[@]}"; do
    cp -f "$backup/$f" "$data/$f" || { err "Restauration impossible : $f"; return 1; }
    if ! cmp -s "$backup/$f" "$data/$f"; then
      err "Verification echouee apres restauration : $f"
      return 1
    fi
    restored=$((restored + 1))
  done
  rm -f -- "$backup/${MOD_FILES[0]}" "$backup/${MOD_FILES[1]}" "$backup/${MOD_FILES[2]}" && rmdir -- "$backup" 2>/dev/null
  say "Traduction francaise desinstallee ($restored fichier(s) d'origine restaure(s))."
  patch_save "$(save_path_for "$data")" 1
  say "Le jeu est revenu a son etat d'origine (anglais)."
  return 0
}

do_status() {
  local data="$1" f state backup save lang
  if ! [ -d "$data" ]; then
    err "Dossier introuvable : $data"
    return 1
  fi
  backup="$data/$BACKUP_NAME"
  say "Dossier : $data"
  for f in "${MOD_FILES[@]}"; do
    if [ ! -e "$data/$f" ]; then
      state="absent"
    elif cmp -s "$MOD_DIR/$f" "$data/$f"; then
      state="installe (identique au mod)"
    elif [ -f "$backup/$f" ] && cmp -s "$backup/$f" "$data/$f"; then
      state="original (mod non installe)"
    else
      state="different du mod (original, ou jeu mis a jour)"
    fi
    printf '  %-24s %s\n' "$f" "$state"
  done
  if [ -d "$backup" ] && [ -f "$backup/${MOD_FILES[0]}" ] && [ -f "$backup/${MOD_FILES[1]}" ] && [ -f "$backup/${MOD_FILES[2]}" ]; then
    say "Sauvegarde d'origine : presente ($backup)"
  else
    say "Sauvegarde d'origine : absente"
  fi
  save="$(save_path_for "$data")"
  if [ -n "$save" ] && [ -f "$save" ]; then
    lang="$(tr -d '\r\n' < "$save" | sed -n 's/.*"G_configLanguage"[^}]*"value"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p')"
    case "$lang" in
      0) say "Langue enregistree : 0 (Espanol)" ;;
      1) say "Langue enregistree : 1 (English)" ;;
      2) say "Langue enregistree : 2 (Francais avec le mod / Japonais sans le mod)" ;;
      *) say "Langue enregistree : ?" ;;
    esac
  else
    say "Sauvegarde du jeu : pas encore creee (le jeu la cree au premier lancement)."
  fi
  return 0
}

usage() {
  say "Usage : $0 [install|uninstall|status] [--path DOSSIER_DATA]"
  say "Sans argument : menu interactif."
  say "DOSSIER_DATA = .../Conbunn Cardboard/ConbunnCardboard_Data (detecte automatiquement sinon)."
}

main() {
  local action="" custom_path=""
  while [ $# -gt 0 ]; do
    case "$1" in
      install|uninstall|status) action="$1" ;;
      --path)
        shift
        [ $# -gt 0 ] || { err "--path attend un dossier"; return 2; }
        custom_path="$1"
        ;;
      -h|--help) usage; return 0 ;;
      *) err "Option inconnue : $1"; usage; return 2 ;;
    esac
    shift
  done

  local data
  if ! data="$(resolve_data "$custom_path")"; then
    if [ -n "$action" ] || ! [ -t 0 ]; then
      err "Jeu introuvable automatiquement. Relance avec --path DOSSIER_DATA."
      return 1
    fi
    err "Jeu introuvable automatiquement."
    read -r -p "Chemin du dossier ConbunnCardboard_Data : " custom_path || return 1
    data="$(resolve_data "$custom_path")" || { err "Dossier invalide."; return 1; }
  fi

  if [ -z "$action" ]; then
    if ! [ -t 0 ]; then usage; return 2; fi
    say "=== Conbunn Cardboard - traduction francaise ==="
    say "Dossier : $data"
    say "  1) Installer"
    say "  2) Desinstaller"
    say "  3) Etat"
    local choice
    read -r -p "Choix [1-3] : " choice || return 0
    case "$choice" in
      1) action=install ;;
      2) action=uninstall ;;
      3) action=status ;;
      *) err "Choix invalide."; return 2 ;;
    esac
  fi

  case "$action" in
    install) do_install "$data" ;;
    uninstall) do_uninstall "$data" ;;
    status) do_status "$data" ;;
  esac
}

main "$@"
