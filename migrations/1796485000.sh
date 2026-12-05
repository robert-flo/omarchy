echo "Deduplicate omarchy-personal: snippet only, no Include drop-in"

# Retire TEMPORAL local hook that re-adds Include=.../omarchy-personal.conf
# after refresh (conflicts with the packaged snippet injector; was for #82).
rm -f "$HOME/.config/omarchy/hooks/pre-refresh-pacman.d/10-omarchy-personal"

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
