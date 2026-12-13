#!/bin/sh
# =====================================================================
# Configure supabase/.env pour la production.
#
# À lancer APRÈS avoir généré les secrets :
#   cd /volume1/docker/laviequibouscule/supabase
#   cp .env.example .env
#   sh utils/generate-keys.sh --update-env
#   sh utils/add-new-auth-keys.sh --update-env
#   NAS_HOST=laviequibouscule.i234.me sh ../scripts/configure-env.sh
#
# Le script ne touche pas aux secrets générés (POSTGRES_PASSWORD,
# JWT_SECRET, ANON_KEY, SERVICE_ROLE_KEY, SUPABASE_PUBLISHABLE_KEY,
# SUPABASE_SECRET_KEY, VAULT_ENC_KEY, etc.).
#
# Les valeurs SMTP / Stripe / Resend restent à éditer à la main :
#   vi .env
# =====================================================================

set -eu

: "${NAS_HOST:?Définir NAS_HOST=laviequibouscule.i234.me}"

if [ ! -f .env ]; then
    echo "ERREUR : .env introuvable. Lancer generate-keys.sh d'abord." >&2
    exit 1
fi

if [ ! -f docker-compose.yml ]; then
    echo "ERREUR : lancer le script depuis le dossier supabase/." >&2
    exit 1
fi

LVQB_ROOT="${LVQB_ROOT:-/volume1/docker/laviequibouscule}"
DASHBOARD_PASSWORD="${DASHBOARD_PASSWORD:-}"

set_value() {
    key="$1"
    value="$2"
    if grep -q "^${key}=" .env; then
        awk -v k="$key" -v v="$value" '
            BEGIN { FS = OFS = "=" }
            $1 == k { print k "=" v; next }
            { print }
        ' .env > .env.tmp
        mv .env.tmp .env
    else
        printf '%s=%s\n' "$key" "$value" >> .env
    fi
}

set_value LVQB_ROOT "$LVQB_ROOT"
set_value SUPABASE_PUBLIC_URL "https://${NAS_HOST}/sb"
set_value API_EXTERNAL_URL "https://${NAS_HOST}/sb/auth/v1"
set_value SITE_URL "https://${NAS_HOST}"
set_value ADDITIONAL_REDIRECT_URLS "https://${NAS_HOST}/*"
set_value API_GW_HTTP_PORT "127.0.0.1:8000"
set_value APP_URL "https://${NAS_HOST}"
set_value FUNCTIONS_VERIFY_JWT "false"
set_value STORAGE_FILE_SIZE_LIMIT "1073741824"
set_value STUDIO_DEFAULT_ORGANIZATION "La vie qui bouscule"
set_value STUDIO_DEFAULT_PROJECT "Production"

if [ -n "$DASHBOARD_PASSWORD" ]; then
    set_value DASHBOARD_PASSWORD "$DASHBOARD_PASSWORD"
fi

# Les valeurs JSON doivent être entre guillemets simples dans .env :
# sinon l'ancien Compose de DSM mange les guillemets internes et
# storage-api plante avec « Unable to parse JWT_JWKS value to JSON ».
quote_json() {
    key="$1"
    line=$(grep "^${key}=" .env | head -1)
    [ -z "$line" ] && return 0
    value=${line#*=}
    case "$value" in
        \'*\') value=${value#\'}; value=${value%\'} ;;
        \"*\") value=${value#\"}; value=${value%\"} ;;
    esac
    awk -v k="$key" -v v="'${value}'" '
        BEGIN { FS = OFS = "=" }
        $1 == k { print k "=" v; next }
        { print }
    ' .env > .env.tmp
    mv .env.tmp .env
}

quote_json JWT_KEYS
quote_json JWT_JWKS

echo ""
echo "OK : .env configuré pour https://${NAS_HOST}"
echo ""
echo "À vérifier / éditer manuellement dans .env :"
echo "  - DASHBOARD_PASSWORD (mot de passe Studio)"
echo "  - ENABLE_EMAIL_AUTOCONFIRM (true pour un premier test sans Resend)"
echo "  - SMTP_* (Resend)"
echo "  - STRIPE_* (clés, prix, portail, webhook)"
echo "  - RESEND_WEBHOOK_SECRET"
echo ""
grep -E '^(LVQB_ROOT|SUPABASE_PUBLIC_URL|API_EXTERNAL_URL|SITE_URL|ADDITIONAL_REDIRECT_URLS|API_GW_HTTP_PORT|APP_URL|FUNCTIONS_VERIFY_JWT|STORAGE_FILE_SIZE_LIMIT)=' .env
