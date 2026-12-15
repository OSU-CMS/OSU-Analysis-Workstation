#!/usr/bin/env bash
# Base packages, the shared scratch area, and the login profile that points every
# bash session at the shared env, scratch, and T3 data.

# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"
require_root

grep -q '^ID="almalinux"' /etc/os-release || warn "not AlmaLinux -- written for AlmaLinux 9, check package names"

log "Installing base packages"
# All from the base AlmaLinux repos except fuse-sshfs (EPEL on EL9), which ASC's
# setup already provides -- the script doesn't add any repository itself.
dnf install -y tmux git smartmontools fuse-sshfs bzip2 wget

getent group "$MQ_GROUP" >/dev/null || die "group $MQ_GROUP not found -- it comes from AD, ask ASC"

log "Scratch area $WORK_ROOT"
# Group-writable with the sticky bit (like /tmp, but only for $MQ_GROUP): students can
# create their own directory and can't delete anyone else's. The login profile below
# creates /var/scratch/<user> (mode 700) on first login.
mkdir -p "$WORK_ROOT"
chown root:"$MQ_GROUP" "$WORK_ROOT"
chmod 1770 "$WORK_ROOT"

log "Login profile /etc/profile.d/milliqan.sh"
profile=$(cat <<EOF
# milliqan workstation environment (written by milliqan/workstation/provision/10_base.sh)
export MILLIQAN_ENV="$ENV_ROOT/miniforge3/envs/$ENV_NAME"
export T3DATA="$MOUNT_ROOT"
export MQ_SCRATCH="$WORK_ROOT/\$USER"
# Private scratch directory, created on first login (fails silently for non-members).
[ -d "\$MQ_SCRATCH" ] || mkdir -m 700 "\$MQ_SCRATCH" 2>/dev/null
alias mqpython="\$MILLIQAN_ENV/bin/python3"
# Activate the shared env in the current shell.
mqenv() { source "$ENV_ROOT/miniforge3/bin/activate" "$ENV_NAME"; }
EOF
)
write_if_changed /etc/profile.d/milliqan.sh "$profile" && echo "written" || echo "unchanged"
chmod 644 /etc/profile.d/milliqan.sh

log "Done"
