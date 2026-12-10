Ordine di riavvio: configura i valori locali del cluster con `PIZERO_HOST`, `PIZERO_IP`, `MACPRO_HOST` e `MACPRO_IP` in `~/.env.local` o `~/.env.nodes`, quindi riavvia prima il nodo DNS/proxy e poi il nodo gateway. Mantieni AdGuardHome e unbound coerenti con la configurazione locale.

AdGuardHome: configura `bootstrap_dns` in base agli upstream DNS scelti per l'ambiente e evita file `.bak` nella directory di AdGuardHome.

NetworkManager: prima di modificare le connessioni, esegui `nmcli connection show` e verifica profili duplicati o scollegati.
