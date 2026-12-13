<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Maintenance

## Monitoring resource consumption

    /system/resource/print
    /container/print
    /disk/print detail

Observe router memory, container memory, CPU and TMPFS usage.

NAND write counters represent whole-device storage activity
and cannot independently attribute writes to the container.

## Updating

The update.rsc script performs read-only preflight checks.
It does not stop, remove or replace containers.

### Preparation

1. Schedule a maintenance window.
2. Back up RouterOS configuration.
3. Record the existing container settings securely.
4. Verify the replacement archive SHA256.
5. Confirm sufficient persistent storage and available RAM.
6. Retain the old archive and startup script for rollback.
7. Edit and run update.rsc.

### Stop automatic startup

    /system/scheduler/disable [find where name="zabbix-lite-autostart"]

Confirm that the startup script is not running.

### Stop the old container

    /container/stop [find where name="zabbix-proxy-lite"]
    /container/print

Wait until the container is fully stopped.

Local pending monitoring data may be lost.

### Remove the old container

    /container/remove [find where name="zabbix-proxy-lite"]
    /container/print

Wait for removal and filesystem cleanup to finish.

Do not proceed until the previous container is absent and
the old root filesystem is no longer in use.

### Import the replacement

Create a replacement container using the verified new archive.

Retain the existing network and environment configuration.

Use the same RAM-backed root and layer directories.
Preserve any custom container settings.

Review the original install.rsc container-add command
as a reference, but do not rerun the complete installer.

Wait for extraction to finish.

### Restore automatic startup

Update the archive filename in the startup script.

Start the container manually.

Validate configuration synchronization, monitoring data,
resource usage and application logs.

Enable the scheduler only after successful validation:

    /system/scheduler/enable [find where name="zabbix-lite-autostart"]

Verify reboot recovery during a maintenance window.

## Rollback

Keep the previous archive available.

Disable automatic startup and stop the replacement container.

Wait for complete removal of the replacement container.

Recreate the previous container using its original
configuration and retained image archive.

Restore the previous startup script archive reference.

Validate operation before enabling the scheduler.

## Uninstalling

The uninstall.rsc script performs read-only preflight checks.

It does not remove configuration.

Back up the router configuration before proceeding.

### Remove application objects

Disable the LITE startup scheduler.

Stop the LITE container and wait until it is fully stopped.

Remove only the verified LITE container.

Wait for removal and filesystem cleanup to finish.

Remove the dedicated startup scheduler and script.

### Review shared dependencies

Before removing the VETH, bridge, IP address or environment
list, confirm that no other service references them.

Do not remove shared networking or environment objects.

Review firewall rules, NAT rules, routing, interface lists,
SNMP access and any custom administrative configuration.

Remove only configuration created exclusively for LITE
that is no longer required.

### Restore storage settings

Review all remaining containers.

Restore the previously recorded global container paths
only if doing so will not affect another container.

Remove the dedicated TMPFS disk only after confirming that
no process or container configuration references it.

Do not reset global settings to empty values unless those
were the original settings.

Image archives are intentionally retained.

Delete them manually only after they are no longer needed.

## Release candidate limitations

The update and uninstall procedures have not completed
native end-to-end integration testing.

The preflight scripts deliberately avoid automatic
destructive operations.
