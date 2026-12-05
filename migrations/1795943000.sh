echo "Silence omarchy-personal GPGME noise for non-root pacman"

# Immediate relief for the legacy Include-based conf (pre-snippet onboarding).
if [[ -f /etc/pacman.d/omarchy-personal.conf ]]; then
  sudo sed -i -E 's/^SigLevel\s*=.*/SigLevel = PackageRequired DatabaseNever/' /etc/pacman.d/omarchy-personal.conf
fi

# Drop cached DB signatures left from when release signed the DB.
sudo rm -f \
  /var/lib/pacman/sync/omarchy-personal.db.sig \
  /var/lib/pacman/sync/omarchy-personal.files.sig \
  /var/lib/pacman/sync/omarchy.db.sig \
  /var/lib/pacman/sync/omarchy.files.sig

# Rewrite pacman.conf from the channel template + pre-refresh hook (snippet with DatabaseNever).
omarchy refresh pacman

# Orphan Include file is unused after refresh; remove so it cannot be re-included by hand.
if [[ -f /etc/pacman.d/omarchy-personal.conf ]] &&
  ! grep -q 'omarchy-personal.conf' /etc/pacman.conf; then
  sudo rm -f /etc/pacman.d/omarchy-personal.conf
fi
