#!/usr/bin/env bash
# Shared, read-only Python/ROOT env for all students: Miniforge at
# $ENV_ROOT/miniforge3 with one env built from ../environment.yml.
# Pass --update to bring an existing env in line with environment.yml.

# shellcheck source=../lib.sh
source "$(dirname "$0")/../lib.sh"
require_root

update=false
[[ ${1:-} == --update ]] && update=true

conda="$ENV_ROOT/miniforge3/bin/conda"
env_prefix="$ENV_ROOT/miniforge3/envs/$ENV_NAME"

if [[ ! -x $conda ]]; then
    log "Installing Miniforge into $ENV_ROOT/miniforge3"
    mkdir -p "$ENV_ROOT"
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    # Miniforge releases don't ship .sha256 files; GitHub's release API gives each
    # asset's SHA-256, and naming the exact release keeps installer and checksum matched.
    asset="Miniforge3-Linux-$(uname -m).sh"
    release=$(wget -nv -O - https://api.github.com/repos/conda-forge/miniforge/releases/latest) \
        || die "could not query GitHub for the latest Miniforge release"
    read -r tag url expected < <(python3 -c '
import json, sys
release = json.load(sys.stdin)
for a in release["assets"]:
    if a["name"] == sys.argv[1] and (a.get("digest") or "").startswith("sha256:"):
        print(release["tag_name"], a["browser_download_url"], a["digest"][len("sha256:"):])
' "$asset" <<<"$release") || true
    [[ -n ${expected:-} ]] || die "no $asset with a SHA-256 digest in the latest Miniforge release"
    log "Miniforge $tag"
    wget -nv -O "$tmp/miniforge.sh" "$url" || die "Miniforge download failed (see wget's message above)"
    actual=$(sha256sum "$tmp/miniforge.sh" | awk '{print $1}')
    [[ $expected == "$actual" ]] || die "Miniforge installer checksum mismatch"
    bash "$tmp/miniforge.sh" -b -p "$ENV_ROOT/miniforge3"
else
    log "Miniforge already at $ENV_ROOT/miniforge3"
fi

if [[ ! -d $env_prefix ]]; then
    log "Creating env $ENV_NAME (ROOT is large -- expect several minutes)"
    "$conda" env create -f "$WS_DIR/environment.yml"
elif $update; then
    log "Updating env $ENV_NAME from environment.yml"
    "$conda" env update -n "$ENV_NAME" -f "$WS_DIR/environment.yml" --prune
else
    log "Env $ENV_NAME already exists (use --update to sync it with environment.yml)"
fi

# Exact record of what's installed (every package's URL + md5), since environment.yml
# pins only a few versions. Rebuild an identical env with
#   conda create -n <name> --file environment.lock.txt
# A previous lock that differs is kept with its date, so changes can be diffed.
lock="$ENV_ROOT/environment.lock.txt"
new_lock=$(mktemp)
"$conda" list -n "$ENV_NAME" --explicit --md5 > "$new_lock"
if [[ -f $lock ]] && ! cmp -s "$lock" "$new_lock"; then
    old="$ENV_ROOT/environment.lock.$(date -r "$lock" +%F).txt"
    mv "$lock" "$old"
    log "Env changed -- previous lock kept as $old (diff it against $lock)"
fi
mv "$new_lock" "$lock"
# Copy next to these scripts so it can be committed to the repo alongside environment.yml.
cp "$lock" "$WS_DIR/environment.lock.txt"
[[ -n ${SUDO_USER:-} ]] && chown "$SUDO_USER" "$WS_DIR/environment.lock.txt"
log "Lock file: $lock (copy in $WS_DIR/environment.lock.txt)"

log "Permissions: readable by everyone, writable by root only"
chown -R root:root "$ENV_ROOT"
chmod -R go-w,a+rX "$ENV_ROOT"

log "Verifying imports"
"$env_prefix/bin/python3" - <<'EOF'
import uproot, awkward, awkward_pandas, hist, numpy, pandas, matplotlib
import ROOT
h = ROOT.TH1F("h", "h", 10, 0, 1)
h.Fill(0.5)
assert h.GetEntries() == 1
for m in (uproot, awkward, numpy, pandas, matplotlib, hist):
    print(f"{m.__name__:12s} {m.__version__}")
print(f"{'ROOT':12s} {ROOT.gROOT.GetVersion()}")
EOF
log "Done"
