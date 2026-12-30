# Serwery Linux (konfiguracja pomocnicza)

Dwa kontenery Docker (obraz `ubuntu`) w GNS3, na których działają usługi potrzebne sieci:

- `srw1.sh`: dnsmasq (DHCP, DNS i TFTP na `10.10.50.10`), chrony (NTP na `10.10.50.11`), rsyslog (syslog na `10.10.50.11`),
- `srw2.sh`: klient SSH i SNMP serwera zarządzającego (`10.10.50.12`).

Uwaga: konfiguracja serwerów Linux pełni rolę pomocniczą na potrzeby uruchomienia usług testowych w GNS3
(DHCP, DNS, TFTP, NTP, syslog, SSH/SNMP) i została przygotowana z pomocą asystenta AI. Głównym zakresem
projektu jest konfiguracja urządzeń Cisco (`configs/`).

Hasła i klucze w skryptach są zamaskowane (`<hasło>`, `<klucz>`).
GNS3 nie zachowuje stanu kontenerów, więc skrypt uruchamia się po każdym otwarciu projektu — można go bezpiecznie
wkleić bezpośrednio w konsoli serwera (funkcja kończy się przez `return 1`, więc brak internetu na `eth1` nie zamknie
sesji konsoli) albo zapisać do pliku i uruchomić:

```bash
cat > /root/srw1.sh <<'SCRIPT'
# ... treść servers/srw1.sh ...
SCRIPT
bash /root/srw1.sh
```

Plik `/etc/resolv.conf` na kontenerach wskazuje `192.168.122.1` i `1.1.1.1` na potrzeby `apt-get`, więc odpytywanie
wewnętrznego DNS (`internet.lab.internal`) z `srw2` wymaga jawnego wskazania `@10.10.50.10` (lub ręcznej zmiany
`/etc/resolv.conf` po instalacji pakietów). Przed testem TFTP (T10) należy utworzyć plik `/srv/tftp/test.txt` na `srw1`.
