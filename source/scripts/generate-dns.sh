#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only

set -eu

umask 022

DNS_SERVERS="${DNS_SERVERS:-}"
DNS_SEARCH="${DNS_SEARCH:-}"
DNS_TIMEOUT="${DNS_TIMEOUT:-2}"
DNS_ATTEMPTS="${DNS_ATTEMPTS:-3}"

if [ -z "$DNS_SERVERS" ]; then
    echo "ERROR: DNS_SERVERS must be specified" >&2
    exit 1
fi

export DNS_SERVERS DNS_SEARCH DNS_TIMEOUT DNS_ATTEMPTS

awk '
BEGIN {
    servers=ENVIRON["DNS_SERVERS"]
    search=ENVIRON["DNS_SEARCH"]
    timeout=ENVIRON["DNS_TIMEOUT"]
    attempts=ENVIRON["DNS_ATTEMPTS"]

    if (servers ~ /[\r\n]/ || search ~ /[\r\n]/) {
        print "ERROR: multiline DNS value" > "/dev/stderr"
        exit 1
    }

    if (timeout !~ /^[0-9]+$/ || timeout < 1 || timeout > 30) {
        print "ERROR: invalid DNS_TIMEOUT" > "/dev/stderr"
        exit 1
    }

    if (attempts !~ /^[0-9]+$/ || attempts < 1 || attempts > 5) {
        print "ERROR: invalid DNS_ATTEMPTS" > "/dev/stderr"
        exit 1
    }

    gsub(/,/, " ", servers)
    count=split(servers, addresses, /[ \t]+/)

    total=0

    for (i=1; i<=count; i++) {
        address=addresses[i]

        if (address == "")
            continue

        if (address !~ /^[0-9a-fA-F:.]+$/) {
            print "ERROR: invalid DNS address" > "/dev/stderr"
            exit 1
        }

        if (!(address in seen)) {
            seen[address]=1
            total++

            if (total > 3) {
                print "ERROR: maximum 3 DNS servers" > "/dev/stderr"
                exit 1
            }

            print "nameserver " address
        }
    }

    if (total == 0) {
        print "ERROR: no DNS servers specified" > "/dev/stderr"
        exit 1
    }

    if (search != "") {
        gsub(/,/, " ", search)

        if (search !~ /^[a-zA-Z0-9_. \t-]+$/) {
            print "ERROR: invalid DNS_SEARCH" > "/dev/stderr"
            exit 1
        }

        print "search " search
    }

    print "options timeout:" timeout " attempts:" attempts
}
' > /etc/resolv.conf.tmp

chmod 0644 /etc/resolv.conf.tmp

cat /etc/resolv.conf.tmp > /etc/resolv.conf

rm -f /etc/resolv.conf.tmp

echo "DNS configuration generated"
