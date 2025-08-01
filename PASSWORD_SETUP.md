# 🔐 Configurazione Password DXSpider

## Panoramica

Il sistema DXSpider Mojo ora supporta la configurazione automatica della password per l'utente sysop durante l'inizializzazione del container.

## Configurazione Password

### 1. File .env
La password è configurata nel file `.env` attraverso la variabile:

```bash
# Password per l'utente sysop (usata per connessioni privilegiate)
SYSOP_PASSWORD=changeme123
```

### 2. Modifica Password
Per cambiare la password predefinita:

```bash
# Edita il file .env
nano .env

# Modifica la riga
SYSOP_PASSWORD=la_tua_password_sicura

# Riavvia il container per applicare le modifiche
docker compose down
docker compose up -d
```

### 3. Sicurezza Password
Raccomandazioni per una password sicura:

- **Minimo 8 caratteri**
- **Combina lettere maiuscole e minuscole**
- **Includi numeri e caratteri speciali**
- **Evita informazioni personali** (callsign, nome, date)
- **Non usare password comuni**

Esempio di password sicura: `Dx$p1d3r2025!`

## Utilizzo Password

### Connessione Telnet
```bash
telnet localhost 7300
```

1. Inserisci il tuo callsign: `IU3QEZ`
2. Se richiesto, inserisci la password: `la_tua_password`

### Cambio Password via Console
Una volta connesso al cluster via telnet:

```
set/password nuova_password_sicura
```

### Reset Password
Se dimentichi la password:

1. **Ferma il container**: `docker compose down`
2. **Rimuovi i dati utente**: `docker run --rm -v $(pwd)/data:/data busybox rm -f /data/local_data/users.v3j`
3. **Riavvia**: `docker compose up -d`

Il sistema ricreerà automaticamente l'utente con la password del file `.env`.

## Configurazioni Avanzate

### Password per Utenti Multipli
Il sistema configura automaticamente solo l'utente sysop. Per altri utenti:

1. Connettiti come sysop
2. Usa i comandi DXSpider per gestire altri utenti:
   ```
   set/register <callsign>
   set/password <callsign> <password>
   ```

### Backup Configurazione
Salva sempre una copia del file `.env` configurato:

```bash
cp .env .env.backup
```

## Troubleshooting

### Password Non Funziona
- Verifica che `.env` contenga `SYSOP_PASSWORD=la_tua_password`
- Controlla che il container sia stato riavviato dopo la modifica
- Verifica nei log: `docker compose logs`

### File Utenti Corrotto
```bash
# Reset completo
docker compose down
docker run --rm -v $(pwd)/data:/data busybox rm -rf /data/local_data/users.v3j
docker compose up -d
```

### Log Setup Password
Controlla nei log del container:
```bash
docker compose logs | grep -i password
```

Dovresti vedere:
```
Setting password for sysop user IU3QEZ...
Password set successfully for IU3QEZ in /spider/local_data/users.v3
```

---

## Sicurezza Importante 🚨

1. **Cambia sempre** la password predefinita `changeme123`
2. **Non condividere** le password via email o chat non criptate  
3. **Usa password uniche** per ogni installazione
4. **Monitora i log** per accessi non autorizzati
5. **Aggiorna regolarmente** le password del cluster

La sicurezza del tuo cluster DX dipende dalla robustezza delle tue password!
