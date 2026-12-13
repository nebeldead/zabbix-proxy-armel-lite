<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Architecture

## Startup sequence

    Persistent internal storage
    +-------------------------+
    | Local image TAR archive |
    +------------+------------+
                 |
                 | RouterOS Scheduler / container repull
                 v
    RAM filesystem (TMPFS)
    +-----------------------------------------+
    | Image layers                            |
    | Root filesystem                         |
    | Writable overlay and overlay workdir    |
    | Temporary files                         |
    | SQLite database                         |
    +----------------------+------------------+
                           |
                           v
                    Zabbix Proxy
                           |
                           v
                    Zabbix Server

## Persistent state

Persistent storage contains the compressed image archive
and RouterOS configuration.

The image archive is not used as a writable database.

## Volatile state

TMPFS holds image layers, root filesystem, writable
overlay and application runtime files.

The proxy also uses a memory-based monitoring history buffer.

These are separate consumers of physical RAM.

## Startup

RouterOS Scheduler invokes a startup script.

The script waits for TMPFS, checks the local image archive,
restores missing image content and starts the container.

The container entrypoint prepares runtime directories,
generates DNS and Zabbix configuration, restores ICMP
capabilities, validates configuration and launches the proxy.

## Process model

Tini acts as PID 1.

Zabbix Proxy runs under UID/GID 1997 after initialization.

## Storage limitations

The 64 MiB TMPFS size is a configured upper limit,
not a reservation of physical RAM.

Monitor actual filesystem consumption and router memory.

RouterOS itself may perform persistent writes.
The container architecture avoids intentional persistent
runtime storage but does not guarantee zero device writes.
