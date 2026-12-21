#!/bin/sh
# =====================================================================
# Sauvegarde quotidienne du NAS (base + fichiers Storage + .env).
#
# À exécuter en root via DSM → Planificateur de tâches (script utilisateur),
# par exemple chaque nuit à 03:30.
#
#   /volume1/docker/laviequibouscule/scripts/backup-nas.sh
#
# ⚠️ Le fichier .env contient JWT_SECRET et VAULT_ENC_KEY : sans eux,
# les messages différés chiffrés et les sessions sont irrécupérables.
# Copier ce fichier hors du NAS (disque chiffré / gestionnaire de mots
# de passe), pas seulement dans le dossier backups.
# =====================================================================

set -eu

# Les archives contiennent la base, les médias et les secrets (.env) :
# aucun autre compte du NAS ne doit pouvoir les lire.
umask 077

ROOT="${LVQB_ROOT:-/volume1/docker/laviequibouscule}"
BACKUP_DIR="${ROOT}/backups"
KEEP_DAYS="${KEEP_DAYS:-14}"
STAMP=$(date +%Y%m%d-%H%M%S)

mkdir -p "$BACKUP_DIR"

POSTGRES_PASSWORD=$(grep '^POSTGRES_PASSWORD=' "${ROOT}/supabase/.env" | cut -d= -f2-)

echo "[$(date)] dump PostgreSQL"
docker exec -e PGPASSWORD="$POSTGRES_PASSWORD" supabase-db \
    pg_dump -U postgres -h 127.0.0.1 -Fc postgres \
    > "${BACKUP_DIR}/db-${STAMP}.dump"

echo "[$(date)] archive Storage"
tar -czf "${BACKUP_DIR}/storage-${STAMP}.tar.gz" \
    -C "${ROOT}/supabase/volumes" storage

echo "[$(date)] copie de .env (secrets)"
cp "${ROOT}/supabase/.env" "${BACKUP_DIR}/env-${STAMP}.bak"
chmod 600 "${BACKUP_DIR}/env-${STAMP}.bak"

find "$BACKUP_DIR" -type f -mtime +"$KEEP_DAYS" -delete

echo "[$(date)] sauvegarde terminée : ${BACKUP_DIR}/db-${STAMP}.dump"
