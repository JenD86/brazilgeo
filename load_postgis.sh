#!/bin/bash

set -e

DATA_DIR="/home/jen/Desktop/brazilgeo/data/anm"
DB="sigmine"
DB_USER="jen"
DB_PASS="sigmine"

export PGPASSWORD="$DB_PASS"

LAYERS=(
  "AREA_SERVIDAO"
  "ARRENDAMENTO"
  "BLOQUEIO"
  "BRASIL"
  "PROTECAO_FONTE"
  "RESERVAS_GARIMPEIRAS"
)

for LAYER in "${LAYERS[@]}"; do
  ZIP="$DATA_DIR/${LAYER}.zip"
  TABLE=$(echo "$LAYER" | tr '[:upper:]' '[:lower:]')
  
  if [ -f "$ZIP" ]; then
    echo "Loading $LAYER -> $TABLE..."
    ogr2ogr -f "PostgreSQL" \
      "PG:host=localhost dbname=$DB user=$DB_USER password=$DB_PASS" \
      "/vsizip/$ZIP/$LAYER.shp" \
      -nln "$TABLE" \
      -lco GEOMETRY_NAME=geom \
      -lco FID=gid \
      -nlt PROMOTE_TO_MULTI \
      -overwrite \
      -skipfailures \
      --config PG_USE_COPY NO \
      -progress
    echo "Done: $TABLE"
  else
    echo "SKIP: $ZIP not found"
  fi
done

echo ""
echo "=== All layers loaded ==="
psql -h localhost -U "$DB_USER" -d "$DB" -c "\dt"
