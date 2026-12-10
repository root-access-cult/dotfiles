Ordine di riavvio: prima pizero (10.200.0.4), poi macpro (10.200.0.2), così AdGuardHome e unbound sono già pronti quando br0 e nftables tornano operativi.
AdGuardHome.yaml: mantieni solo IPv4 in bootstrap_dns (1.0.0.1, 1.1.1.1) ed evita di lasciare file .bak nella directory /opt/AdGuardHome.
NetworkManager: prima di toccare connessioni su macpro, controlla sempre nmcli connection show per non lasciare profili doppi o scollegati (DEVICE: —)
