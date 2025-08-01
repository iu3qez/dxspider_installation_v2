#!/bin/bash

# DXSpider Docker Quick Start Script
# Questo script automatizza il setup iniziale del container DXSpider

set -e

echo "==============================================================="
echo "      DXSpider Mojo Docker - Setup Script"
echo "==============================================================="

# Colori per output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funzione per stampa colorata
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}$1${NC}"
}

# Verifica prerequisiti
check_prerequisites() {
    print_header "Verifica prerequisiti..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker non è installato. Installa Docker prima di continuare."
        exit 1
    fi
    
    # Check for docker compose (V2) or docker-compose (V1)
    if ! (docker compose version &> /dev/null || command -v docker-compose &> /dev/null); then
        print_error "Docker Compose non è installato. Installa Docker Compose prima di continuare."
        exit 1
    fi
    
    print_status "Docker e Docker Compose sono installati correttamente"
}

# Crea file .env se non esiste
setup_env_file() {
    print_header "Setup file di configurazione..."
    
    if [ ! -f ".env" ]; then
        print_status "Creazione file .env da template..."
        cp .env.example .env
        print_warning "IMPORTANTE: Modifica il file .env con le tue informazioni prima di avviare il container!"
        echo ""
        echo "Campi da modificare in .env:"
        echo "- DXCALL: Callsign del tuo cluster"
        echo "- SELFCALL: Il tuo callsign personale"
        echo "- MYNAME: Il tuo nome"
        echo "- EMAIL: Il tuo indirizzo email"
        echo "- MYLOCATOR: Il tuo locator"
        echo "- MYQTH: La tua QTH"
        echo ""
        read -p "Vuoi modificare il file .env ora? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            ${EDITOR:-nano} .env
        fi
    else
        print_status "File .env già esistente"
    fi
}

# Crea directory per i dati
setup_data_directories() {
    print_header "Setup directory dati..."
    
    mkdir -p data/spider
    mkdir -p data/local
    mkdir -p data/local_cmd
    mkdir -p data/local_data
    
    print_status "Directory dati create"
}

# Build e avvio del container
build_and_start() {
    print_header "Build e avvio del container..."
    
    print_status "Building Docker image..."
    docker compose build
    
    print_status "Avvio del container..."
    docker compose up -d
    
    print_status "Container avviato con successo"
}

# Mostra status e informazioni
show_status() {
    print_header "Status del container..."
    
    # Mostra container status
    docker compose ps
    
    # Leggi le porte dal file .env se esiste
    local telnet_port=7300
    local web_port=8080
    
    if [ -f ".env" ]; then
        telnet_port=$(grep "^TELNET_PORT=" .env 2>/dev/null | cut -d'=' -f2 || echo "7300")
        web_port=$(grep "^WEB_PORT=" .env 2>/dev/null | cut -d'=' -f2 || echo "8080")
    fi
    
    echo ""
    print_status "Container DXSpider è in esecuzione!"
    echo ""
    echo "Accesso al cluster:"
    echo "  - Telnet: telnet localhost ${telnet_port}"
    echo "  - Web interface: http://localhost:${web_port}"
    echo "  - Console: docker compose exec dxspider dx"
    echo ""
    echo "Comandi utili:"
    echo "  - Logs: docker compose logs -f dxspider"
    echo "  - Stop: docker compose down"
    echo "  - Shell: docker compose exec dxspider bash"
    echo ""
}

# Funzione principale
main() {
    print_header "Inizio setup DXSpider Docker..."
    echo ""
    
    check_prerequisites
    setup_env_file
    setup_data_directories
    build_and_start
    
    # Attesa per l'avvio del container
    print_status "Attesa avvio del container (30 secondi)..."
    sleep 30
    
    show_status
    
    print_header "Setup completato!"
    print_status "Il tuo cluster DXSpider Mojo è ora operativo."
}

# Gestione parametri command line
case "${1:-}" in
    "build")
        print_header "Build Docker image..."
        docker compose build
        ;;
    "start")
        print_header "Avvio container..."
        docker compose up -d
        show_status
        ;;
    "stop")
        print_header "Stop container..."
        docker compose down
        ;;
    "logs")
        print_header "Visualizzazione logs..."
        docker compose logs -f dxspider
        ;;
    "shell")
        print_header "Accesso shell container..."
        docker compose exec dxspider bash
        ;;
    "console")
        print_header "Accesso console DXSpider..."
        docker compose exec dxspider dx
        ;;
    "mariadb")
        print_header "Avvio con supporto MariaDB completo..."
        docker compose -f docker-compose.mariadb.yml up --build -d
        ;;
    "dev")
        print_header "Avvio modalità sviluppo..."
        docker compose -f docker-compose.dev.yml up --build -d
        ;;
    "perl")
        print_header "Avvio con immagine Perl base..."
        docker compose -f docker-compose.perl.yml up --build -d
        ;;
    "alpine")
        print_header "Avvio con Alpine Perl..."
        docker compose -f docker-compose.alpine.yml up --build -d
        ;;
    "simple")
        print_header "Avvio setup semplificato..."
        docker compose -f docker-compose.simple.yml up --build -d
        ;;
    "status")
        show_status
        ;;
    "help"|"-h"|"--help")
        echo "DXSpider Docker Setup Script"
        echo ""
        echo "Utilizzo: $0 [comando]"
        echo ""
        echo "Comandi disponibili:"
        echo "  (nessuno)  - Setup completo iniziale"
        echo "  build      - Build Docker image"
        echo "  start      - Avvia container"
        echo "  stop       - Ferma container"
        echo "  logs       - Mostra logs"
        echo "  shell      - Accedi alla shell del container"
        echo "  console    - Accedi alla console DXSpider"
        echo "  status     - Mostra status container"
        echo "  mariadb    - Avvia con supporto MariaDB completo"
        echo "  dev        - Avvia in modalità sviluppo"
        echo "  perl       - Avvia con immagine Perl base (build veloce)"
        echo "  alpine     - Avvia con Alpine Perl (immagine leggera)"
        echo "  simple     - Avvia setup semplificato (repository nel container)"
        echo "  help       - Mostra questo aiuto"
        ;;
    *)
        main
        ;;
esac
