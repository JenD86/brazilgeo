#!/bin/bash

set -e

BASE_URL="https://dadosabertos.anm.gov.br/SIGMINE"
DEST="/home/jen/Desktop/brazilgeo/data"
LOG="$DEST/sync.log"

mkdir -p "$DEST"

echo "===== $(date) START =====" >> "$LOG"

FILES=(
  "AREA_SERVIDAO.zip"
  "ARRENDAMENTO.zip"
  "BLOQUEIO.zip"
  "BRASIL.zip"
  "PROTECAO_FONTE.zip"
  "RESERVAS_GARIMPEIRAS.zip"
)

for FILE in "${FILES[@]}"; do
  URL="$BASE_URL/$FILE"
  OUT="$DEST/$FILE"

  echo "Fetching $FILE..." >> "$LOG"

  wget \
    --user-agent="Mozilla/5.0" \
    --header="Accept: */*" \
    --header="Connection: keep-alive" \
    --timestamping \
    --tries=3 \
    --timeout=60 \
    -O "$OUT" \
    "$URL" >> "$LOG" 2>&1 || echo "FAILED: $FILE" >> "$LOG"

done

echo "===== $(date) END =====" >> "$LOG"
echo "" >> "$LOG"
