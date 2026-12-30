#!/bin/bash
# srw1: dnsmasq (DHCP, DNS, TFTP), chrony (NTP), rsyslog (syslog).
# Skrypt pomocniczy dla usług testowych w GNS3 (poza głównym zakresem konfiguracji Cisco); przygotowany z pomocą asystenta AI.
# Hasła i klucze zamaskowane (<hasło>, <klucz>).
# Można wkleić bezpośrednio w konsoli srw1 lub zapisać jako /root/srw1.sh i uruchomić przez: bash /root/srw1.sh
setup_srw1() {
if ! (command -v dnsmasq >/dev/null && command -v chronyd >/dev/null && command -v rsyslogd >/dev/null && command -v ip >/dev/null); then
 /gns3/bin/udhcpc -i eth1 -q -n
 printf 'nameserver 192.168.122.1\nnameserver 1.1.1.1\n' > /etc/resolv.conf
 getent hosts archive.ubuntu.com >/dev/null || { echo "BRAK INTERNETU: sprawdz kabel eth1"; return 1; }
 apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y -o Acquire::Retries=5 dnsmasq chrony rsyslog iproute2 iputils-ping tcpdump || { echo "BLAD INSTALACJI PAKIETOW"; return 1; }
fi
ip addr add 10.10.50.10/27 dev eth0 2>/dev/null
ip addr add 10.10.50.11/27 dev eth0 2>/dev/null
ip link set eth0 up
ip route add 10.0.0.0/8 via 10.10.50.30 2>/dev/null
mkdir -p /srv/tftp /run/dnsmasq /var/lib/misc /run/chrony /var/lib/chrony
cat > /etc/dnsmasq.conf <<'EOF'
listen-address=10.10.50.10
bind-interfaces
domain=lab.internal
local=/lab.internal/
no-resolv
host-record=internet.lab.internal,10.1.1.1
dhcp-authoritative
no-ping
log-dhcp
log-queries
log-facility=/var/log/dnsmasq.log
dhcp-option=option:dns-server,10.10.50.10
dhcp-range=set:hq10,10.10.10.10,10.10.10.250,255.255.255.0,12h
dhcp-option=tag:hq10,option:router,10.10.10.254
dhcp-range=set:hq20,10.10.20.10,10.10.20.120,255.255.255.128,12h
dhcp-option=tag:hq20,option:router,10.10.20.126
dhcp-range=set:hq30,10.10.30.10,10.10.31.250,255.255.254.0,12h
dhcp-option=tag:hq30,option:router,10.10.31.254
dhcp-range=set:hq40,10.10.40.5,10.10.40.58,255.255.255.192,1h
dhcp-option=tag:hq40,option:router,10.10.40.62
dhcp-range=set:a10,10.10.12.10,10.10.12.120,255.255.255.128,24h
dhcp-option=tag:a10,option:router,10.10.12.126
dhcp-range=set:a30,10.10.32.10,10.10.32.120,255.255.255.128,24h
dhcp-option=tag:a30,option:router,10.10.32.126
dhcp-range=set:b10,10.10.12.138,10.10.12.184,255.255.255.192,24h
dhcp-option=tag:b10,option:router,10.10.12.190
dhcp-range=set:b30,10.10.32.138,10.10.32.184,255.255.255.192,24h
dhcp-option=tag:b30,option:router,10.10.32.190
enable-tftp
tftp-root=/srv/tftp
tftp-port-range=50000,50100
EOF
cat > /etc/chrony/chrony.conf <<'EOF'
bindaddress 10.10.50.11
allow 10.0.0.0/8
local stratum 10
keyfile /etc/chrony/chrony.keys
driftfile /var/lib/chrony/chrony.drift
EOF
echo '1 MD5 ASCII:<klucz>' > /etc/chrony/chrony.keys
chmod 640 /etc/chrony/chrony.keys
cat > /etc/rsyslog-net.conf <<'EOF'
module(load="imudp")
input(type="imudp" port="514" address="10.10.50.11")
template(name="Net" type="string" string="%timegenerated% %fromhost-ip% %msg%\n")
action(type="omfile" file="/var/log/network.log" template="Net")
EOF
pkill dnsmasq 2>/dev/null; pkill chronyd 2>/dev/null; pkill rsyslogd 2>/dev/null
sleep 1
dnsmasq -C /etc/dnsmasq.conf
chronyd -x -u root -f /etc/chrony/chrony.conf
rsyslogd -f /etc/rsyslog-net.conf
sleep 1
pgrep -a dnsmasq; pgrep -a chronyd; pgrep -a rsyslogd
}
setup_srw1
