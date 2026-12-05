echo "Silence omarchy-personal GPGME noise for non-root pacman"

# Retire TEMPORAL local hook that re-adds Include=.../omarchy-personal.conf.
rm -f "$HOME/.config/omarchy/hooks/pre-refresh-pacman.d/10-omarchy-personal"

# Drop Include lines + drop-in so refresh cannot leave a duplicate stanza.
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

# Rewrite pacman.conf from the channel template + pre-refresh hook (snippet with DatabaseNever).
omarchy refresh pacman
