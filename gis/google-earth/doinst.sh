if [ -x /usr/bin/update-desktop-database ]; then
    /usr/bin/update-desktop-database -q usr/share/applications
fi

if [ -x /usr/bin/update-mime-database ]; then
    /usr/bin/update-mime-database usr/share/mime > /dev/null 2>&1
fi

if [ -e usr/share/icons/hicolor/icon-theme.cache ]; then
    if [ -x /usr/bin/gtk-update-icon-cache ]; then
        /usr/bin/gtk-update-icon-cache -f usr/share/icons/hicolor >/dev/null 2>&1
    fi
fi

# This rogue file is somehow being installed in -current but not in 15.0:
if [ -e usr/share/applications/intent.cache ]; then
  rm usr/share/applications/intent.cache
fi
