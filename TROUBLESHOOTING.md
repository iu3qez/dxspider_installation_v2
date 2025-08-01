# DXSpider Docker - Guida Risoluzione Problemi

## 🔧 Problema: "No such file or directory" durante l'avvio

### Causa
Il problema si verifica quando i **volumi bind** sovrascrivono il repository DXSpider creato durante il build del container.

```
dxspider-mojo  | -bash: line 1: ./perl/create_sysop.pl: No such file or directory
dxspider-mojo  | Warning: DXVars.pm not found at /spider/local/DXVars.pm
```

### Soluzioni

#### 1. 🎯 **Setup Semplificato** (Raccomandato per la prima volta)
```bash
# Usa il setup senza volume bind per il repository
docker compose -f docker-compose.simple.yml up --build -d

# OPPURE
make simple-start
```

**Vantaggi:**
- ✅ Avvio immediato senza problemi
- ✅ Repository spider integrato nel container
- ✅ Solo i dati essenziali in volumi esterni

**Svantaggi:**
- ❌ Modifiche al codice spider perse al restart
- ❌ Meno flessibilità per sviluppo

#### 2. 🔧 **Setup Completo** (Per sviluppo avanzato)
```bash
# Prima eliminazione dei volumi esistenti
rm -rf ./data/spider

# Poi avvio normale
docker compose up --build -d
```

**Processo:**
1. Il container rileva che `/home/sysop/spider` è vuoto
2. Clona automaticamente il repository DXSpider
3. Configura tutto correttamente

#### 3. 🏔️ **Setup Alpine/Perl** (Alternativa leggera)
```bash
# Prova con immagine diversa
docker compose -f docker-compose.alpine.yml up --build -d

# OPPURE
make alpine-start
```

## 🔍 Diagnosi del Problema

### Controlla lo stato dei volumi
```bash
# Verifica cosa c'è nei volumi
ls -la ./data/spider/
ls -la ./data/local/

# Se spider è vuoto, è questo il problema
```

### Controlla i logs del container
```bash
# Logs dettagliati
docker compose logs -f dxspider

# Logs dell'entrypoint
docker compose logs dxspider | grep "Initializing\|Warning\|Error"
```

### Test manuale dell'entrypoint
```bash
# Accedi al container e testa manualmente
docker compose exec dxspider bash

# Verifica se il repository esiste
ls -la /home/sysop/spider/
ls -la /home/sysop/spider/perl/

# Testa il comando che fallisce
cd /home/sysop/spider && ls -la perl/create_sysop.pl
```

## 📋 Confronto Soluzioni

| Setup | Repository | Config | Dati | Sviluppo | Prod |
|-------|------------|--------|------|----------|------|
| **Simple** | Container | Volume | Volume | ⚠️ | ✅ |
| **Standard** | Volume | Volume | Volume | ✅ | ✅ |
| **Dev** | Volume | Volume | Volume | ✅ | ⚠️ |
| **Alpine** | Container/Volume | Volume | Volume | ✅ | ✅ |

## 🚀 Procedura Passo-Passo per Risoluzione

### Passo 1: Stop dei container esistenti
```bash
docker compose down
docker compose -f docker-compose.*.yml down  # tutti i compose files
```

### Passo 2: Pulizia volumi (opzionale)
```bash
# Se vuoi ricominciare da zero
rm -rf ./data/

# OPPURE solo il repository problematico
rm -rf ./data/spider/
```

### Passo 3: Scelta della soluzione
```bash
# Soluzione A: Setup semplificato (più facile)
make simple-start

# Soluzione B: Setup standard (più flessibile)
make start

# Soluzione C: Setup con Perl (più veloce)
make perl-start
```

### Passo 4: Verifica funzionamento
```bash
# Controlla che tutto sia ok
./test-ports.sh

# Verifica i logs
docker compose logs dxspider | tail -20

# Test di connessione
telnet localhost 7300
```

## 💡 Suggerimenti

### Per prima installazione:
- Usa `make simple-start` per evitare problemi

### Per sviluppo:
- Usa `make start` dopo aver pulito i volumi

### Per produzione:
- Usa `make simple-start` o `make perl-start`

### Per debug:
- Usa `make dev-start` con volumi puliti

## 🆘 Se nulla funziona

```bash
# Reset completo
make clean
rm -rf ./data/
docker system prune -f

# Riparti da zero
make setup
```

Questo dovrebbe risolvere qualsiasi problema di configurazione!
