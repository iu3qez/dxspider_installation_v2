# 🏆 DXSpider Mojo Container - Guida Utilizzo

## ✅ Setup Completato con Successo!

Il tuo container DXSpider Mojo è ora **attivo e funzionante**!

## 🌐 Accesso ai Servizi

### Interfaccia Web Mojo
- **URL**: http://localhost:8083
- **Descrizione**: Interfaccia web moderna per DXSpider
- **Funzionalità**: Monitoring DX spots, statistiche, ricerca

### Connessione Telnet DX Cluster  
- **Host**: localhost
- **Porta**: 7300
- **Comando**: `telnet localhost 7300`
- **Callsign**: IU3QEZ

## 🎮 Comandi di Gestione

### Avvio del Sistema
```bash
# Setup semplificato (raccomandato)
make simple-start

# Oppure direttamente
docker compose -f docker-compose.simple.yml up -d
```

### Controllo Stato
```bash
# Stato container
docker compose -f docker-compose.simple.yml ps

# Log in tempo reale
docker compose -f docker-compose.simple.yml logs -f

# Health check
docker compose -f docker-compose.simple.yml ps
```

### Arresto Sistema
```bash
# Stop semplificato
make simple-stop

# Oppure direttamente  
docker compose -f docker-compose.simple.yml down
```

## 🔧 Configurazione Attuale

- **Cluster Callsign**: IU3QEZ-2
- **Personal Callsign**: IU3QEZ  
- **Password Sysop**: changeme123 (configurata in .env come SYSOP_PASSWORD)
- **Nome**: Simo
- **Email**: iu3qez@gmail.com
- **Locator**: JN55RR
- **QTH**: Thiene,Italy
- **Timezone**: Europe/Rome

⚠️ **IMPORTANTE**: Cambia la password predefinita nel file `.env` prima di usare il sistema in produzione!

## 📝 Connessione DX Cluster

1. **Via Telnet**:
   ```bash
   telnet localhost 7300
   ```
   
2. **Al login inserire**: `IU3QEZ`

3. **Se richiesta, la password è**: `changeme123` (definita in .env come SYSOP_PASSWORD)

4. **Comandi DX disponibili**:
   - `sh/dx` - Mostra ultimi DX spots
   - `sh/dx 20m` - DX spots su 20 metri
   - `sh/wwv` - Propagazione
   - `set/password <new_password>` - Cambia password utente
   - `help` - Lista comandi disponibili

## 🌐 Interfaccia Web

1. Apri browser su: **http://localhost:8083**
2. Accesso diretto senza login
3. Funzionalità disponibili:
   - Real-time DX spots
   - Statistiche cluster
   - Ricerca storica
   - Monitoring band conditions

## 🔍 Troubleshooting

### Container non parte
```bash
# Controlla log errori
docker compose -f docker-compose.simple.yml logs

# Rebuild se necessario
docker compose -f docker-compose.simple.yml build --no-cache
```

### Porte occupate
```bash
# Cambia porte in .env
echo "TELNET_PORT=7301" >> .env
echo "WEB_PORT=8084" >> .env
```

### Reset completo
```bash
# Stop e rimuovi tutto
docker compose -f docker-compose.simple.yml down
docker system prune -f

# Restart
make simple-start
```

## 📚 Altre Configurazioni Disponibili

- **docker-compose.yml**: Setup completo con volumi persistenti
- **docker-compose.dev.yml**: Development con bind mounts  
- **docker-compose.mariadb.yml**: Con database MariaDB
- **docker-compose.perl.yml**: Immagine base Perl (più veloce)
- **docker-compose.alpine.yml**: Immagine Alpine (più leggera)

## 🎯 Status: FUNZIONANTE ✅

- ✅ Container attivo
- ✅ Telnet port 7300 accessibile  
- ✅ Web port 8083 accessibile
- ✅ Configurazione corretta
- ✅ DXSpider Mojo operativo

**Il tuo DX Cluster è pronto per l'uso!** 🚀
