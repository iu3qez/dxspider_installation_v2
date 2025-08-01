#!/bin/bash

# DXSpider Health Check Script
# Verifica che il cluster sia operativo

set -e

# Funzione di logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] HEALTHCHECK: $1"
}

# Verifica che il processo cluster.pl sia in esecuzione
check_process() {
    if pgrep -f "cluster.pl" > /dev/null; then
        log "Process cluster.pl is running"
        return 0
    else
        log "ERROR: Process cluster.pl is not running"
        return 1
    fi
}

# Verifica che la porta telnet sia in ascolto
check_telnet_port() {
    if netstat -ln | grep -q ":7300.*LISTEN"; then
        log "Telnet port 7300 is listening"
        return 0
    else
        log "ERROR: Telnet port 7300 is not listening"
        return 1
    fi
}

# Verifica che il file di configurazione esista
check_config() {
    if [ -f "/spider/local/DXVars.pm" ]; then
        log "Configuration file exists"
        return 0
    else
        log "ERROR: Configuration file /spider/local/DXVars.pm not found"
        return 1
    fi
}

# Verifica che il repository spider sia clonato
check_spider_repo() {
    if [ -d "/home/sysop/spider" ] && [ -f "/home/sysop/spider/perl/cluster.pl" ]; then
        log "DXSpider repository found"
        return 0
    else
        log "WARNING: DXSpider repository not found or incomplete"
        return 1
    fi
}

# Test di connessione basico
test_connection() {
    # Timeout di 5 secondi per il test
    if echo "quit" | timeout 5 telnet localhost 7300 >/dev/null 2>&1; then
        log "Basic connection test passed"
        return 0
    else
        log "WARNING: Basic connection test failed (might be normal during startup)"
        return 0  # Non consideriamo questo un errore fatale
    fi
}

# Esegui tutti i controlli
main() {
    log "Starting health check..."
    
    local exit_code=0
    
    # Controlli essenziali
    check_spider_repo || exit_code=1
    check_process || exit_code=1
    check_config || exit_code=1
    
    # Controlli di rete (non bloccanti durante startup)
    if [ -f "/spider/local_data/.initialized" ]; then
        check_telnet_port || exit_code=1
        test_connection
    else
        log "Container not fully initialized yet, skipping network checks"
    fi
    
    if [ $exit_code -eq 0 ]; then
        log "Health check passed"
    else
        log "Health check failed"
    fi
    
    exit $exit_code
}

# Esegui main function
main "$@"
