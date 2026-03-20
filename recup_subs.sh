#!/bin/bash
#
# Télécharge les sous-titres d'une playlist YouTube et génère un prompt
# pour associer les timecodes dans NotebookLM.
set -o pipefail

readonly PROMPT_FILE="00_consignes_notebooklm.txt"

# Affiche une erreur et quitte
err() {
  echo "Erreur : $*" >&2
  exit 1
}

main() {
  if [[ $# -eq 0 ]]; then
    err "Tu dois fournir l'URL d'une playlist YouTube. Usage: $0 \"URL\""
  fi

  local playlist_url="$1"

  echo "0. Récupération du nom de la playlist..."
  local playlist_name
  # Ajout de --playlist-end 1 et 2>/dev/null pour éviter l'erreur "Broken pipe"
  playlist_name=$(yt-dlp --js-runtimes node --flat-playlist --playlist-end 1 \
    -O "%(playlist_title)s" --no-warnings "${playlist_url}" 2>/dev/null \
    | head -n 1)

  # Si pas de nom trouvé (ex: vidéo unique), on met un nom par défaut
  if [[ -z "${playlist_name}" || "${playlist_name}" == "NA" ]]; then
    playlist_name="Video_Youtube"
  fi

  # Nettoie le nom pour éviter les erreurs de dossier
  playlist_name=$(echo "${playlist_name}" | tr -d '\/:*?"<>|')

  # Configuration des logs en double affichage (Terminal + Fichier)
  mkdir -p logs
  local log_file
  log_file="logs/${playlist_name}_$(date +%Y%m%d_%H%M%S).log"
  exec > >(tee -a "${log_file}") 2>&1
  echo "--- Début de l'extraction. Logs : ${log_file} ---"

  local out_dir="output/${playlist_name}"
  echo "Création du dossier : ${out_dir}"
  mkdir -p "${out_dir}"

  local prompt_path="${out_dir}/${PROMPT_FILE}"

  echo "1. Téléchargement et conversion des sous-titres en SRT..."
  # L'option --convert-subs srt nettoie automatiquement les balises VTT complexes
  yt-dlp --cookies-from-browser firefox \
         --js-runtimes node \
         --write-auto-subs --write-subs \
         --sub-lang fr \
         --convert-subs srt \
         --skip-download \
         -o "${out_dir}/%(playlist_index)02d_%(title)s.%(ext)s" \
         "${playlist_url}" || err "Échec du téléchargement."

  echo "1.5. Renommage en .txt pour NotebookLM..."
  # Renomme les fichiers .srt (ou .vtt si la conversion a échoué) en .txt
  for sub_file in "${out_dir}"/*.srt "${out_dir}"/*.vtt; do
    if [[ -f "$sub_file" ]]; then
      mv "$sub_file" "${sub_file%.*}.txt"
    fi
  done

  echo "2. Création du prompt pour NotebookLM..."

  cat <<EOF > "${prompt_path}"
Tu es un assistant qui analyse des transcriptions de vidéos.
Présume que chacun de ces documents texte (hors ce prompt) sont des sous-titres de transcription vidéo.
Chaque document texte fourni porte le titre d'une vidéo.

RÈGLE STRICTE POUR LES SOURCES :
Pour CHAQUE affirmation, tu DOIS créer un lien cliquable vers le moment précis de la vidéo.
Format exigé : [Titre de la vidéo - MM:SS](URL_DE_LA_VIDEO&t=Xs)
Calcule les secondes (Xs) à partir du timecode pour créer le lien.

LISTE DES VIDÉOS ET LEURS URLS DE BASE :
EOF

  # Ajoute la liste des URL au prompt avec la même numérotation
  yt-dlp --js-runtimes node --flat-playlist \
    --print "- %(playlist_index)02d_%(title)s : %(webpage_url)s" \
    "${playlist_url}" >> "${prompt_path}" \
    || err "Impossible de lire la playlist."

  echo "Terminé ! Les fichiers .txt sont dans le dossier '${out_dir}'."
}

main "$@"