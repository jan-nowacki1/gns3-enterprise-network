#!/bin/bash
# srw2: klient SSH i SNMP serwera zarządzającego.
# Skrypt pomocniczy dla usług testowych w GNS3 (poza głównym zakresem konfiguracji Cisco); przygotowany z pomocą asystenta AI.
# Hasła i klucze zamaskowane (<hasło>, <klucz>).
# Wklejany w konsoli srw2 po każdym otwarciu projektu GNS3 (kontener nie zachowuje stanu).
command -v snmpget >/dev/null && command -v ssh >/dev/null || {
 /gns3/bin/udhcpc -i eth1 -q -n
 printf 'nameserver 192.168.122.1\nnameserver 1.1.1.1\n' > /etc/resolv.conf
 getent hosts archive.ubuntu.com >/dev/null || { echo "BRAK INTERNETU: sprawdz kabel eth1"; exit 1; }
 apt-get update
 DEBIAN_FRONTEND=noninteractive apt-get install -y -o Acquire::Retries=5 iproute2 iputils-ping tcpdump openssh-client snmp traceroute
}
ip addr add 10.10.50.12/27 dev eth0 2>/dev/null
ip link set eth0 up
ip route add 10.0.0.0/8 via 10.10.50.30 2>/dev/null
mkdir -p ~/.ssh ~/.snmp
cat > ~/.ssh/config <<'EOF'
Host 10.*
 KexAlgorithms +diffie-hellman-group14-sha1
 HostKeyAlgorithms +ssh-rsa
EOF
chmod 600 ~/.ssh/config
cat > ~/.snmp/snmp.conf <<'EOF'
defVersion 3
defSecurityName netmon
defSecurityLevel authPriv
defAuthType SHA
defPrivType AES
defAuthPassphrase <hasło>
defPrivPassphrase <hasło>
EOF
chmod 600 ~/.snmp/snmp.conf
echo GOTOWE
