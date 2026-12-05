echo "Deduplicate omarchy-personal: snippet only, sync user pre-refresh hook"

HOOK_DIR="$HOME/.config/omarchy/hooks/pre-refresh-pacman.d"
PACKAGED_HOOK="${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy/hooks/pre-refresh-pacman.d/omarchy-personal-repo"

# Retire TEMPORAL local hook that re-adds Include=.../omarchy-personal.conf
# after refresh (conflicts with the packaged snippet injector; was for #82).
rm -f "$HOOK_DIR/10-omarchy-personal"

# Settings only seeds /etc/skel; existing machines keep a stale user copy.
# Sync the packaged hook so refresh strips Include and injects DatabaseNever.
if [[ -r $PACKAGED_HOOK ]]; then
  mkdir -p "$HOOK_DIR"
  install -m 0755 "$PACKAGED_HOOK" "$HOOK_DIR/omarchy-personal-repo"
fi

# Drop Include lines + drop-in immediately (even before refresh).
if grep -q 'omarchy-personal\.conf' /etc/pacman.conf 2>/dev/null; then
  tmp=$(mktemp)
  sudo grep -v 'omarchy-personal\.conf' /etc/pacman.conf >"$tmp"
  sudo install -m 0644 "$tmp" /etc/pacman.conf
  rm -f "$tmp"
fi
sudo rm -f /etc/pacman.d/omarchy-personal.conf

# Drop cached DB signatures left from when release signed the DB.
sudo rm -f \
  /var/lib/pacman/sync/omarchy-personal.db.sig \
  /var/lib/pacman/sync/omarchy-personal.files.sig \
  /var/lib/pacman/sync/omarchy.db.sig \
  /var/lib/pacman/sync/omarchy.files.sig

# Rewrite from channel template + pre-refresh hook (snippet with DatabaseNever).
omarchy refresh pacman
