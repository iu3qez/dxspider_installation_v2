# DXSpider Docker - Confronto Immagini Base

## Opzioni Disponibili

| Variante | Base Image | Dimensione | Build Time | Vantaggi | Svantaggi |
|----------|------------|------------|------------|----------|-----------|
| **Standard** | ubuntu:24.04 | ~800MB | ~5 min | LTS, compatibile, sicuro | Più grande, build lento |
| **Perl** | perl:5.38-bullseye | ~600MB | ~3 min | Perl ottimizzato, build veloce | Debian 11 (meno recente) |
| **Alpine** | perl:5.38-alpine | ~200MB | ~2 min | Molto leggero, veloce | Potenziali incompatibilità |
| **MariaDB** | ubuntu:22.04 | ~900MB | ~6 min | Supporto MariaDB completo | Più pesante |
| **Dev** | ubuntu:24.04 | ~800MB | ~5 min | Debug, volume bind | Solo per sviluppo |

## Raccomandazioni per Uso

### 🚀 **Perl Base** (Raccomandato per produzione)
```bash
# Setup veloce con immagine Perl ottimizzata
docker compose -f docker-compose.perl.yml up -d
# OPPURE
make perl-start
```

**Vantaggi:**
- ✅ Build 40% più veloce
- ✅ Perl già ottimizzato
- ✅ CPAN preinstallato
- ✅ Tutte le dipendenze core incluse
- ✅ Dimensione ridotta

### 🏔️ **Alpine** (Per deployment leggeri)
```bash
# Immagine ultra-leggera
docker compose -f docker-compose.alpine.yml up -d
# OPPURE
make alpine-start
```

**Vantaggi:**
- ✅ Dimensione minima (~200MB vs ~800MB)
- ✅ Build velocissimo
- ✅ Sicurezza elevata
- ✅ Ideale per container orchestration

**Attenzione:** Possibili problemi di compatibilità con alcuni moduli Perl

### 🐧 **Ubuntu Standard** (Compatibilità massima)
```bash
# Massima compatibilità
docker compose up -d
```

**Quando usarlo:**
- Massima compatibilità richiesta
- Primo deployment
- Problemi con altre varianti

### 🗄️ **MariaDB** (Database integrato)
```bash
# Con database completo
docker compose -f docker-compose.mariadb.yml up -d
# OPPURE
make mariadb-start
```

**Quando usarlo:**
- Hai bisogno di database persistente
- Funzionalità MariaDB specifiche
- Setup enterprise

## Dettagli Tecnici

### Differenze nelle Immagini Base

#### perl:5.38-bullseye
```dockerfile
FROM perl:5.38-bullseye
# Perl 5.38 precompilato
# CPAN preconfigurato
# Toolchain build completa
# Debian 11 stabile
```

#### perl:5.38-alpine
```dockerfile
FROM perl:5.38-alpine
# Perl 5.38 ottimizzato per Alpine
# Package manager apk
# Libc musl (più leggera)
# Sicurezza hardened
```

### Moduli Perl Inclusi

| Modulo | Ubuntu | Perl Base | Alpine | Note |
|--------|--------|-----------|--------|------|
| Core Perl | ✅ | ✅ | ✅ | Sempre presente |
| CPAN | ✅ | ✅ | ✅ | Gestione dipendenze |
| Build Tools | ✅ | ✅ | ⚠️ | Alpine usa musl |
| System libs | ✅ | ✅ | ⚠️ | Compatibilità binari |

## Performance Comparison

### Build Time (test su hardware medio)
```
Ubuntu Standard:  ~300 secondi
Perl Base:        ~180 secondi  (-40%)
Alpine:           ~120 secondi  (-60%)
MariaDB:          ~360 secondi  (+20%)
```

### Runtime Memory
```
Ubuntu Standard:  ~150MB RAM
Perl Base:        ~130MB RAM  (-13%)
Alpine:           ~80MB RAM   (-47%)
MariaDB:          ~200MB RAM  (+33%)
```

### Image Size (dopo build)
```
Ubuntu Standard:  ~800MB
Perl Base:        ~600MB  (-25%)
Alpine:           ~200MB  (-75%)
MariaDB:          ~900MB  (+12%)
```

## Come Scegliere

1. **Primo setup o massima compatibilità** → Ubuntu Standard
2. **Produzione con build frequenti** → Perl Base
3. **Deploy su risorse limitate** → Alpine
4. **Serve database integrato** → MariaDB
5. **Sviluppo e debug** → Dev

## Test delle Immagini

```bash
# Test rapido di tutte le varianti
make perl-start && sleep 30 && make perl-stop
make alpine-start && sleep 30 && make alpine-stop
make mariadb-start && sleep 30 && make mariadb-stop
```
