# DXSpider Docker - Compatibilità Pacchetti

## Problema con libdbd-mariadb-perl

Il pacchetto `libdbd-mariadb-perl` non è disponibile in Ubuntu 24.04, causando errori durante il build:

```
E: Package 'libdbd-mariadb-perl' has no installation candidate
```

## Soluzioni Disponibili

### 1. Setup Standard (Raccomandato)
**File:** `Dockerfile` + `docker-compose.yml`
- **Base:** Ubuntu 24.04 LTS
- **MariaDB Support:** Tramite `libdbd-mysql-perl` (compatibile)
- **Vantaggi:** Più recente, sicuro, supporto LTS lungo
- **Utilizzo:**
  ```bash
  docker compose up --build -d
  # OPPURE
  make start
  ```

### 2. Setup MariaDB Completo
**File:** `Dockerfile.ubuntu22` + `docker-compose.mariadb.yml`
- **Base:** Ubuntu 22.04 LTS
- **MariaDB Support:** Completo con `libdbd-mariadb-perl`
- **Vantaggi:** Supporto nativo MariaDB completo
- **Include:** Database MariaDB integrato
- **Utilizzo:**
  ```bash
  docker compose -f docker-compose.mariadb.yml up --build -d
  # OPPURE
  make mariadb-start
  ```

### 3. Setup Sviluppo
**File:** `docker-compose.dev.yml`
- **Base:** Ubuntu 24.04 LTS
- **Caratteristiche:** Volume bind, debugging, database opzionale
- **Utilizzo:**
  ```bash
  docker compose -f docker-compose.dev.yml up --build -d
  # OPPURE
  make dev-start
  ```

## Confronto Pacchetti

| Pacchetto | Ubuntu 24.04 | Ubuntu 22.04 | Funzionalità |
|-----------|---------------|---------------|--------------|
| `libdbd-mysql-perl` | ✅ Disponibile | ✅ Disponibile | MySQL/MariaDB base |
| `libdbd-mariadb-perl` | ❌ Non disponibile | ✅ Disponibile | MariaDB avanzato |

## Raccomandazioni

- **Per la maggior parte degli utenti:** Usa il setup standard (Ubuntu 24.04)
- **Se hai bisogno di funzionalità MariaDB specifiche:** Usa il setup MariaDB completo
- **Per lo sviluppo:** Usa il setup sviluppo

## Comandi Rapidi

```bash
# Setup standard
make start

# Setup con MariaDB completo
make mariadb-start

# Setup sviluppo
make dev-start

# Visualizza opzioni
make help
```

## Note Tecniche

Il Dockerfile principale include una gestione automatica del problema:

```dockerfile
# Try to install libdbd-mariadb-perl if available
(apt-get install -y libdbd-mariadb-perl 2>/dev/null || echo "libdbd-mariadb-perl not available, using libdbd-mysql-perl instead")
```

Questo garantisce che il build funzioni sempre, utilizzando il driver MySQL come fallback compatibile.
