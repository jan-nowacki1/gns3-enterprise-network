# Sieć korporacyjna w GNS3: redundancja, routing i zabezpieczenia

Projekt sieci dla firmy (ok. 300 osób, 660 hostów: centrala i dwa oddziały) zbudowany w programie GNS3
na urządzeniach Cisco IOSv i IOSvL2. W repozytorium są: schemat, uzasadnione decyzje projektowe (cel, wybór,
alternatywy, kompromisy), konfiguracje 13 urządzeń oraz zrzuty z 13 testów i 5 celowych awarii. Czas realizacji:
ok. 6 tygodni (październik–grudzień 2026).

<p align="center"><img src="docs/schemat_topologii.png" alt="Schemat topologii" width="620"></p>

<details>
<summary>Topologia w GNS3 (zrzut z programu)</summary>

Węzły NAT1 i NAT2 służyły tylko do instalacji pakietów na serwerach i nie są częścią sieci.

<p align="center"><img src="docs/topologia_gns3.png" alt="Topologia w GNS3" width="380"></p>

</details>

## Co zawiera projekt

- **Adresacja:** blok 10.0.0.0/8 z VLSM, osobna podsieć dla każdego VLAN-u w każdej lokalizacji, łącza routowane /31, loopbacki /32.
- **Routing:** OSPFv2 w area 0 z uwierzytelnianiem md5, router-id z Loopback0, `passive-interface default` z wyjątkiem
  łączy routowanych, koszty ustawione tak, by ruch do oddziału szedł przez router aktywny w HSRP.
- **Redundancja bramy:** HSRP v2 z podziałem VLAN-ów między dwa przełączniki rdzeniowe, równoważenie obciążenia per VLAN,
  preempt delay, track interfejsów i uwierzytelnianie md5.
- **Warstwa 2:** Rapid PVST+ z rootem per VLAN rozłożonym między DS1 i DS2 i zgranym z aktywną bramą HSRP, PortFast z
  BPDU Guard, LACP między DS1 i DS2.
- **Brzeg:** dwa routery brzegowe, każdy połączony z oboma dostawcami (ISP1 główny, ISP2 zapasowy), trasy domyślne z
  floating static, NAT w trybie PAT (overload) z route-map.
- **Zabezpieczenia:** nazwane ACL (z nazwą zamiast numeru, np. `pracownicy`, `wan-oddzialy`) na bramach VLAN-ów i portach
  WAN, port security, DHCP snooping, DAI, SSH v2 z ACL na liniach vty, AAA lokalne, banner logowania.
- **Monitoring:** NTP z md5, syslog, SNMPv3 (authPriv).
- **QoS:** znakowanie DSCP EF na przełącznikach dostępowych, shaping i kolejka priorytetowa na łączach WAN.
- **Usługi:** DHCP (z relay na bramach), DNS i TFTP (na serwerach Linux w VLAN 50).

## Weryfikacja

Plan testów T01–T13 (OSPF, HSRP, STP, trasy, PAT, NTP, syslog, SSH, SNMP, TFTP, zabezpieczenia L2, ACL, QoS) oraz pięć
celowych awarii z diagnozą z poleceń `show`:

| Awaria | Co się dzieje |
|---|---|
| B1: oba łącza R-HQ1 do DS | Ruch idzie przez R-HQ2. Priorytety HSRP spadają o 6 (104 i 94), brama się nie przełącza. |
| B2: łącze R-HQ1 do ISP1 | Floating static przez ISP2 przejmuje ruch, PAT zmienia adres wyjściowy. |
| B3: awaria DS1 | DS2 przejmuje wszystkie 6 grup HSRP, po powrocie DS1 odzyskuje rolę po `preempt delay` 60 s. |
| B4: awaria R1 | HSRP oddziału A przechodzi na R2, trasa z centrali ma metrykę 60 przez łącze krzyżowe. |
| B5: łącze R1–DS1 | OSPF znajduje objazd (metryka 40), HSRP w oddziale się nie przełącza. |

## Struktura repozytorium

| Folder | Zawartość |
|---|---|
| `docs/` | Dokumentacja PDF (`dokumentacja.pdf` — decyzje projektowe, testy, awarie; 33 strony A5 ze spisem treści i zakładkami) i ta sama treść jako `.txt`; `schemat_topologii.png` i `topologia_gns3.png` |
| `configs/` | Wydruki `show running-config` 13 urządzeń (hasła i klucze zamaskowane) |
| `screenshots/` | Zrzuty z konsoli: `testy/` i `awarie/B1` … `B5` |
| `servers/` | Skrypty serwerów Linux (DHCP, DNS, TFTP, NTP, syslog, klient SSH i SNMP) |

## Jak czytać dokumentację

Każda decyzja ma ten sam układ: **Cel, Wybór, Uzasadnienie, Alternatywy, Kompromisy**. Najlepiej zacząć od sekcji 1–5
(adresacja, OSPF, HSRP, STP, brzeg) i od części E (schemat, tabela adresacji, testy, awarie, ograniczenia).

## Ograniczenia i zakres weryfikacji

- Przełączniki IOSvL2 w GNS3 nie synchronizują czasu z serwerem NTP (routery IOSv tak). Prawdopodobnie to
  ograniczenie obrazu, nie konfiguracji.
- Zakres zrzutów testowych (T01–T13): zrzuty nie obejmują testów DHCP (ani w centrali, ani w oddziałach — choć relay i pule są skonfigurowane), rozwiązywania nazw DNS (`internet.lab.internal`) oraz ACL VLAN-ów klienckich (`pracownicy`, `wrazliwe`, `glos`, `goscie` — test T12 weryfikuje `wan-oddzialy`, `serwery` i `zarzadzanie`).
- QoS: shaping (2 Mb/s), kolejka priorytetowa EF i znakowanie DSCP są skonfigurowane; na zrzutach T13 niezerowe
  liczniki widać dla `class-default` na łączach WAN (klasy `VOICE-WAN` i `MARK-IN` wymagają generatora ruchu
  głosowego, a efektu kolejkowania nie zmierzono pod obciążeniem).
- Adresy łączy do ISP pochodzą z bloku 10/8 (w realnej sieci byłyby publiczne), a IOSv ma 4 porty, więc nie ma łączy
  R-HQ1–R-HQ2 i R1–R2.
- Serwery Linux są elementem pomocniczym.

## Wykorzystanie asystenta AI

Topologię, konfiguracje urządzeń Cisco, testy funkcjonalne oraz scenariusze awarii wykonałem samodzielnie. Asystent AI
posłużył do weryfikacji fragmentów konfiguracji, redakcji dokumentacji na podstawie moich decyzji projektowych oraz
przygotowania pomocniczych skryptów kontenerów Linux.

## Uwagi

- Obrazy IOSv i IOSvL2 nie są dołączone (licencja Cisco), więc aby odtworzyć lab, potrzebny jest własny dostęp do obrazów.
- Hasła i klucze w opublikowanych plikach `configs/` i `servers/` są zamaskowane; na uruchomionych urządzeniach w labie są one zgodne z zasadą z sekcji 12 dokumentacji (15 losowych znaków, cyfry i litery).

Autor: Jan Nowacki · e-mail: jannowacki360@gmail.com
