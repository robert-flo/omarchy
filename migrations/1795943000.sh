echo "Silence omarchy-personal GPGME noise for non-root pacman"

HOOK_DIR="$HOME/.config/omarchy/hooks/pre-refresh-pacman.d"
PACKAGED_HOOK="${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy/hooks/pre-refresh-pacman.d/omarchy-personal-repo"

rm -f "$HOOK_DIR/10-omarchy-personal"

if [[ -r $PACKAGED_HOOK ]]; then
  mkdir -p "$HOOK_DIR"
  install -m 0755 "$PACKAGED_HOOK" "$HOOK_DIR/omarchy-personal-repo"
fi

if grep -q 'omarchy-personal\.conf' /etc/pacman.conf 2>/dev/null; then
  tmp=$(mktemp)
  sudo grep -v 'omarchy-personal\.conf' /etc/pacman.conf >"$tmp"
  sudo install -m 0644 "$tmp" /etc/pacman.conf
  rm -f "$tmp"
fi
sudo rm -f /etc/pacman.d/omarchy-personal.conf

sudo rm -f \
  /var/lib/pacman/sync/omarchy-personal.db.sig \
  /var/lib/pacman/sync/omarchy-personal.files.sig \
  /var/lib/pacman/sync/omarchy.db.sig \
  /var/lib/pacman/sync/omarchy.files.sig

omarchy refresh pacman
