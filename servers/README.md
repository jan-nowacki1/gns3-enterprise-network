# Serwery Linux (konfiguracja pomocnicza)

Dwa kontenery Docker (obraz ubuntu) w GNS3, na których działają usługi potrzebne sieci:

- `srw1.sh`: dnsmasq (DHCP, DNS i TFTP na 10.10.50.10), chrony (NTP na 10.10.50.11), rsyslog (syslog na 10.10.50.11),
- `srw2.sh`: klient SSH i SNMP serwera zarządzającego (10.10.50.12).

Uwaga. Konfiguracja serwerów Linux pełni rolę pomocniczą na potrzeby uruchomienia usług testowych w GNS3
(DHCP, DNS, TFTP, NTP, syslog, SSH/SNMP) i została przygotowana z pomocą asystenta AI. Głównym zakresem 
projektu jest konfiguracja urządzeń Cisco (configs/).

Hasła i klucze w skryptach są zamaskowane (`<hasło>`, `<klucz>`).
GNS3 nie zachowuje stanu kontenerów, więc skrypt wkleja się w konsoli serwera po każdym otwarciu projektu.
