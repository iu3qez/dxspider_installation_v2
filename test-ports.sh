#!/bin/bash

# Script di test per verificare la configurazione delle porte
# Mostra come le variabili del .env vengono mappate nei compose files

echo "=================================="
echo "   Test Configurazione Porte"
echo "=================================="

# Controlla se esiste il file .env
if [ ! -f ".env" ]; then
    echo "❌ File .env non trovato!"
    echo "Crea il file .env da .env.example"
    exit 1
fi

# Leggi le variabili dal .env
source .env

echo "📋 Configurazione dal file .env:"
echo "   TELNET_PORT = ${TELNET_PORT:-7300} (default: 7300)"
echo "   WEB_PORT = ${WEB_PORT:-8080} (default: 8080)"
echo ""

echo "🐳 Mapping porte Docker Compose:"
echo "   Host:Container"
echo "   ${TELNET_PORT:-7300}:7300 (telnet)"
echo "   ${WEB_PORT:-8080}:8080 (web)"
echo ""

echo "🌐 URLs di accesso:"
echo "   Telnet: telnet localhost ${TELNET_PORT:-7300}"
echo "   Web: http://localhost:${WEB_PORT:-8080}"
echo ""

echo "🔧 Test configurazione compose files:"
for compose_file in docker-compose.yml docker-compose.*.yml; do
    if [ -f "$compose_file" ]; then
        echo "   ✅ $compose_file"
        if docker compose -f "$compose_file" config --quiet 2>/dev/null; then
            echo "      Configurazione valida"
        else
            echo "      ❌ Errore nella configurazione"
        fi
    fi
done

echo ""
echo "✨ Test completato!"
