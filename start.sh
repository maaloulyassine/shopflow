#!/bin/bash
echo "🚀 Démarrage de ShopFlow..."

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Charger .env s'il existe, sinon générer un secret JWT temporaire pour le dev
[ -f "$ROOT_DIR/shopflow-backend/.env" ] && set -a && . "$ROOT_DIR/shopflow-backend/.env" && set +a
export JWT_SECRET="${JWT_SECRET:-$(openssl rand -base64 64 | tr -d '\n')}"

# Tuer les anciens processus si nécessaire
pkill -f spring-boot 2>/dev/null
pkill -f "next dev" 2>/dev/null

# Lancer le Backend en arrière-plan
echo "📦 Lancement du Backend (Spring Boot)..."
cd "$ROOT_DIR/shopflow-backend"
mvn spring-boot:run &
BACKEND_PID=$!

# Lancer le Frontend
echo "💻 Lancement du Frontend (Next.js)..."
cd "$ROOT_DIR/shopflow-frontend"
npm run dev

# Quand on arrête le script avec Ctrl+C, on arrête aussi le backend
trap "kill $BACKEND_PID" EXIT
