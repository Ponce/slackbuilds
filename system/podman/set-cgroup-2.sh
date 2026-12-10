#!/bin/sh
# Configure Slackware -current for Podman: cgroups v2 and a shared root mount.
# Run as root, then reboot. See README.Slackware for what this does.

CGDEF=/etc/default/cgroups

if [ ! -f $CGDEF ] || ! grep -q '^[#[:space:]]*CGROUPS_VERSION=' $CGDEF ; then
  echo "$CGDEF with a CGROUPS_VERSION setting not found." >&2
  echo "This script is for Slackware -current. See README.Slackware." >&2
  exit 1
fi

# Mount cgroup2 instead of the v1 hierarchies at boot (handled by rc.S):
sed -i 's/^[#[:space:]]*CGROUPS_VERSION=.*/CGROUPS_VERSION=2/' $CGDEF
# Delegation-friendly mount options:
if ! grep -q '^CGROUP_V2_MOUNT_OPTS=' $CGDEF ; then
  printf '\nCGROUP_V2_MOUNT_OPTS="-o nsdelegate,memory_recursiveprot"\n' >> $CGDEF
fi
# Controllers for containers. 'cpu' is left out on purpose; see the warning
# in /etc/default/cgroups about real-time scheduling.
if ! grep -q '^CGROUP_V2_CONTROLLERS=' $CGDEF ; then
  printf 'CGROUP_V2_CONTROLLERS="cpuset io memory pids"\n' >> $CGDEF
fi

# Podman needs / to be a shared mount:
if [ -f /etc/rc.d/rc.local ]; then
  grep -q "mount --make-rshared /" /etc/rc.d/rc.local || \
    printf '\nmount --make-rshared /\n' >> /etc/rc.d/rc.local
fi

echo "Done. Reboot, then check that 'stat -fc %T /sys/fs/cgroup' prints cgroup2fs."
