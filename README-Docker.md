# DXSpider Mojo Docker Setup

Questo repository contiene tutto il necessario per eseguire **DXSpider Mojo** in un contenitore Docker.

## Caratteristiche

- ✅ **DXSpider Mojo branch** completo
- ✅ **Configurazione tramite variabili d'ambiente**
- ✅ **Volumi persistenti** per dati e configurazioni
- ✅ **Setup automatico** al primo avvio
- ✅ **Interfaccia web Mojo** esposta sulla porta 8080
- ✅ **Servizio telnet** esposto sulla porta 7300
- ✅ **Health check** integrato

## Quick Start

### 1. Clona il repository
```bash
git clone https://github.com/glaukos78/dxspider_installation_v2.git
cd dxspider_installation_v2
```

### 2. Configura le variabili d'ambiente
```bash
cp .env.example .env
nano .env  # Modifica con i tuoi dati
```

### 3. Scegli la modalità di avvio

#### Opzione A: Setup Standard (Ubuntu 24.04)
```bash
# Build e start
docker compose up --build -d

# Verifica i logs
docker compose logs -f dxspider
```

#### Opzione B: Setup con MariaDB completo (Ubuntu 22.04)
Se hai bisogno del supporto completo per `libdbd-mariadb-perl`:
```bash
# Avvia con supporto MariaDB completo
docker compose -f docker-compose.mariadb.yml up --build -d

# Verifica i logs
docker compose -f docker-compose.mariadb.yml logs -f
```

#### Opzione C: Modalità sviluppo
```bash
# Avvia in modalità sviluppo
docker compose -f docker-compose.dev.yml up --build -d
```

### 4. Accedi al cluster
```bash
# Via telnet
telnet localhost 7300

# Via interfaccia web
http://localhost:8080

# Via console
docker compose exec dxspider dx
```

## Configurazione

### File .env

Modifica il file `.env` con le tue informazioni:

```bash
# Informazioni del cluster
DXCALL=IZ0ABC-5          # Callsign del cluster
SELFCALL=IZ0ABC          # Tuo callsign
MYNAME=Mario Rossi       # Tuo nome
EMAIL=mario@example.com  # Tua email
MYLOCATOR=JN61FW         # Tuo locator
MYQTH=Roma,Italy         # Tua QTH

# Impostazioni opzionali
TIMEZONE=Europe/Rome     # Timezone
```

### Struttura dei volumi

I dati persistenti sono memorizzati in:
```
./data/
├── spider/           # Repository DXSpider completo
├── local/           # Configurazioni locali
├── local_cmd/       # Comandi personalizzati
└── local_data/      # Dati del cluster (utenti, DX spots, etc.)
```

## Comandi utili

### Gestione del contenitore
```bash
# Start/Stop
docker compose up -d
docker compose down

# Rebuild dopo modifiche
docker compose up --build -d

# Accesso alla shell del contenitore
docker compose exec dxspider bash

# Logs
docker compose logs -f dxspider
```

### Accesso al cluster
```bash
# Console DXSpider
docker compose exec dxspider dx

# Console come utente sysop
docker compose exec dxspider su - sysop

# Avvio manuale del cluster
docker compose exec dxspider su - sysop -c "/usr/bin/perl -w /spider/perl/cluster.pl"
```

### Comandi DXSpider utili
```bash
# Mostra versione
show/version

# Mostra configurazione
show/configuration

# Mostra utenti connessi
show/users

# Mostra statistiche
show/dx/statistics
```

## Porte esposte

- **7300**: Porta telnet DXSpider
- **8080**: Interfaccia web Mojo

## Backup e Ripristino

### Backup
```bash
# Backup completo della directory data
tar -czf dxspider-backup-$(date +%Y%m%d).tar.gz ./data/
```

### Ripristino
```bash
# Stop del contenitore
docker compose down

# Ripristino dei dati
tar -xzf dxspider-backup-YYYYMMDD.tar.gz

# Restart del contenitore
docker compose up -d
```

## Risoluzione problemi

### Errore "libdbd-mariadb-perl has no installation candidate"
Questo errore si verifica su Ubuntu 24.04 perché il pacchetto non è disponibile.

**Soluzioni:**
1. **Usa il setup standard** - Il Dockerfile principale gestisce automaticamente questo problema
2. **Usa il setup MariaDB completo**:
   ```bash
   docker compose -f docker-compose.mariadb.yml up --build -d
   ```
3. **Usa il Makefile**:
   ```bash
   make mariadb-start
   ```

### Container non si avvia
```bash
# Controlla i logs
docker compose logs dxspider

# Verifica la configurazione
docker compose config
```

### Problemi di permessi
```bash
# Reset dei permessi
docker compose exec dxspider chown -R sysop:spider /spider/local
```

### Reset completo
```bash
# Stop e rimozione di tutto
docker compose down -v
rm -rf ./data/

# Restart da zero
docker compose up --build -d
```

## Sviluppo

### Build manuale
```bash
docker build -t dxspider-mojo .
```

### Debug
```bash
# Accesso in modalità debug
docker compose exec dxspider bash
cd /spider
su - sysop
```

## Contributi

Per contributi e segnalazioni di bug, apri una issue su GitHub.

## Licenza

Questo progetto è distribuito sotto la stessa licenza di DXSpider.
