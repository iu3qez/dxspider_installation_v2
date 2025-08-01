# DXSpider Docker Makefile

.PHONY: help build start stop restart logs shell console status clean setup dev

# Default target
help: ## Mostra questo aiuto
		@echo "🔐 Password Commands:"
	@echo "  reset-password    - Reset user password (forces re-initialization)"
	@echo "  show-config       - Show current configuration from .env file"
	@echo "  test-connection   - Test telnet connection to cluster"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""

setup: ## Setup iniziale completo
	@echo "🚀 Setup iniziale DXSpider Docker..."
	@./docker-setup.sh

build: ## Build dell'immagine Docker
	@echo "🔨 Building Docker image..."
	@docker compose build

start: ## Avvia il container
	@echo "▶️  Avvio container DXSpider..."
	@docker compose up -d

stop: ## Ferma il container
	@echo "⏹️  Stop container DXSpider..."
	@docker compose down

restart: stop start ## Restart del container

logs: ## Mostra i logs del container
	@echo "📋 Logs DXSpider container:"
	@docker compose logs -f dxspider

shell: ## Accesso shell del container
	@echo "🐚 Accesso shell container..."
	@docker compose exec dxspider bash

console: ## Accesso console DXSpider
	@echo "📻 Accesso console DXSpider..."
	@docker compose exec dxspider dx

status: ## Mostra status del container
	@echo "📊 Status container:"
	@docker compose ps
	@echo ""
	@echo "🌐 Servizi disponibili:"
	@echo "  - Telnet: telnet localhost 7300"
	@echo "  - Web: http://localhost:8080"

health: ## Verifica health del container
	@echo "🏥 Health check:"
	@docker compose exec dxspider /usr/local/bin/healthcheck.sh

clean: ## Pulizia completa (rimuove container, volumi e immagini)
	@echo "🧹 Pulizia completa..."
	@docker compose down -v
	@docker compose down --rmi all
	@rm -rf ./data/

reset: clean setup ## Reset completo (clean + setup)

# Comandi per sviluppo
dev-start: ## Avvia in modalità sviluppo
	@echo "🔧 Avvio modalità sviluppo..."
	@docker compose -f docker-compose.dev.yml up -d

dev-stop: ## Stop modalità sviluppo
	@echo "🔧 Stop modalità sviluppo..."
	@docker compose -f docker-compose.dev.yml down

dev-logs: ## Logs modalità sviluppo
	@docker compose -f docker-compose.dev.yml logs -f dxspider

dev-shell: ## Shell modalità sviluppo
	@docker compose -f docker-compose.dev.yml exec dxspider bash

# Comandi per MariaDB
mariadb-start: ## Avvia con supporto MariaDB completo
	@echo "🗄️  Avvio con MariaDB..."
	@docker compose -f docker-compose.mariadb.yml up -d

mariadb-stop: ## Stop setup MariaDB
	@echo "🗄️  Stop setup MariaDB..."
	@docker compose -f docker-compose.mariadb.yml down

mariadb-logs: ## Logs setup MariaDB
	@docker compose -f docker-compose.mariadb.yml logs -f

# Comandi per immagini Perl ottimizzate
perl-start: ## Avvia con immagine Perl base (build più veloce)
	@echo "🐪 Avvio con immagine Perl..."
	@docker compose -f docker-compose.perl.yml up --build -d

perl-stop: ## Stop immagine Perl
	@echo "🐪 Stop immagine Perl..."
	@docker compose -f docker-compose.perl.yml down

alpine-start: ## Avvia con Alpine Perl (immagine più leggera)
	@echo "🏔️  Avvio con Alpine Perl..."
	@docker compose -f docker-compose.alpine.yml up --build -d

alpine-stop: ## Stop Alpine Perl
	@echo "🏔️  Stop Alpine Perl..."
	@docker compose -f docker-compose.alpine.yml down

# Setup semplificato (senza volume bind per spider repo)
simple-start: ## Avvia setup semplificato (repository nel container)
	@echo "⚡ Avvio setup semplificato..."
	@docker compose -f docker-compose.simple.yml up --build -d

simple-stop: ## Stop setup semplificato
	@echo "⚡ Stop setup semplificato..."
	@docker compose -f docker-compose.simple.yml down

# Operazioni di backup
backup: ## Backup dei dati DXSpider
	@echo "💾 Backup dati DXSpider..."
	@tar -czf dxspider-backup-$(shell date +%Y%m%d-%H%M%S).tar.gz ./data/
	@echo "✅ Backup completato: dxspider-backup-$(shell date +%Y%m%d-%H%M%S).tar.gz"

# Aggiornamenti
update: ## Aggiorna DXSpider dal repository upstream
	@echo "🔄 Aggiornamento DXSpider..."
	@docker compose exec dxspider su - sysop -c "cd /spider && git pull"

# Controllo configurazione
config-check: ## Verifica configurazione
	@echo "⚙️  Verifica configurazione:"
	@docker compose config

# Pulizia selettiva
clean-logs: ## Pulizia logs Docker
	@echo "🧹 Pulizia logs Docker..."
	@docker system prune -f

clean-images: ## Pulizia immagini non utilizzate
	@echo "🧹 Pulizia immagini..."
	@docker image prune -f

# Informazioni sistema
info: ## Informazioni sistema Docker
	@echo "ℹ️  Informazioni sistema:"
	@docker version
	@echo ""
	@docker compose version
	@echo ""
	@docker system df

# Gestione Password
reset-password: ## Reset password utente (forza re-inizializzazione)
	@echo "🔐 Reset password utente..."
	@docker compose down
	@docker run --rm -v $$(pwd)/data:/data busybox rm -f /data/local_data/.initialized /data/local_data/users.v3j
	@echo "✅ Password reset completato. Riavvia il container per applicare la nuova password."

show-config: ## Mostra configurazione attuale dal file .env
	@echo "🔧 Configurazione attuale:"
	@echo "=========================="
	@grep -E "^(DXCALL|SELFCALL|SYSOP_PASSWORD|MYNAME|EMAIL|MYLOCATOR|MYQTH|TIMEZONE|TELNET_PORT|WEB_PORT)=" .env | sed 's/SYSOP_PASSWORD=.*/SYSOP_PASSWORD=***hidden***/'

test-connection: ## Test connessione telnet al cluster
	@echo "🔌 Test connessione telnet..."
	@timeout 5 bash -c 'nc -zv localhost $$(grep TELNET_PORT .env | cut -d= -f2 | sed "s/[^0-9]//g")' 2>/dev/null && echo "✅ Porta telnet accessibile" || echo "❌ Porta telnet non accessibile"
	@timeout 5 bash -c 'nc -zv localhost $$(grep WEB_PORT .env | cut -d= -f2 | sed "s/[^0-9]//g")' 2>/dev/null && echo "✅ Porta web accessibile" || echo "❌ Porta web non accessibile"
