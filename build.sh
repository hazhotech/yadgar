#!/bin/sh
# Cloudflare Pages build step: writes public/config.js from environment variables.
set -e
: "${SUPABASE_URL:?SUPABASE_URL is not set}"
: "${SUPABASE_KEY:?SUPABASE_KEY is not set}"
cat > public/config.js <<CFG
window.YADGAR_CONFIG = { url: "${SUPABASE_URL}", key: "${SUPABASE_KEY}", domain: "${LOGIN_DOMAIN:-yadgar.app}" };
CFG
echo "config.js written"
