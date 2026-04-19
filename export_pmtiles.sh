#!/bin/bash

set -e

DB="sigmine"
DB_USER="jen"
DB_PASS="sigmine"
GEOJSON_DIR="/home/jen/Desktop/brazilgeo/geojson"
OUTPUT="/home/jen/Desktop/brazilgeo/sigmine.pmtiles"

export PGPASSWORD="$DB_PASS"

LAYERS=(
  "area_servidao"
  "arrendamento"
  "bloqueio"
  "brasil"
  "protecao_fonte"
  "reservas_garimpeiras"
)

mkdir -p "$GEOJSON_DIR"

echo "=== Exporting layers to GeoJSON ==="
for LAYER in "${LAYERS[@]}"; do
  echo "Exporting $LAYER..."
  ogr2ogr -f "GeoJSON" \
    "$GEOJSON_DIR/${LAYER}.geojson" \
    "PG:host=localhost dbname=$DB user=$DB_USER password=$DB_PASS" \
    -sql "SELECT * FROM $LAYER" \
    -t_srs EPSG:4326 \
    -overwrite
done

echo ""
echo "=== Generating PMTiles ==="
tippecanoe -o "$OUTPUT" \
  --force \
  --minimum-zoom=0 \
  --maximum-zoom=12 \
  --simplification=10 \
  --drop-densest-as-needed \
  --extend-zooms-if-still-dropping \
  --include=processo \
  --include=nome \
  --include=fase \
  --include=uf \
  --include=subs \
  --include=uso \
  --include=area_ha \
  --include=dsprocesso \
  --layer=area_servidao "$GEOJSON_DIR/area_servidao.geojson" \
  --layer=arrendamento "$GEOJSON_DIR/arrendamento.geojson" \
  --layer=bloqueio "$GEOJSON_DIR/bloqueio.geojson" \
  --layer=brasil "$GEOJSON_DIR/brasil.geojson" \
  --layer=protecao_fonte "$GEOJSON_DIR/protecao_fonte.geojson" \
  --layer=reservas_garimpeiras "$GEOJSON_DIR/reservas_garimpeiras.geojson"

echo ""
echo "=== Done ==="
ls -lh "$OUTPUT"
