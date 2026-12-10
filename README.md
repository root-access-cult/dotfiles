Configurazione: `./bootstrap.sh` installa solo i link e non determina hostname, IP o utenti remoti. Dopo il bootstrap, esegui `./setup-node.sh`: i valori specifici dell'installazione vengono richiesti interattivamente e salvati in `~/.env.local`, escluso da Git. I campi non applicabili possono restare vuoti; riesegui lo script per aggiornarli.

Gli script POSIX con shebang `#!/bin/sh` sono scritti per sintassi POSIX; `zshrc` e `zprofile` sono invece configurazioni specifiche di zsh. I comandi di rete e sistema (SSH, nftables, NetworkManager, DNS) sono opzionali e dipendono dai programmi/servizi installati sul sistema.

Per gli snapshot configura inoltre `ADGUARD_CONFIG` durante `setup-node.sh`. Per i test DNS, esporta `DNS_TEST_IP` prima di eseguire `verify-reboot.sh`.

Prima di modificare connessioni NetworkManager, controlla `nmcli connection show` e verifica eventuali profili duplicati o scollegati.
