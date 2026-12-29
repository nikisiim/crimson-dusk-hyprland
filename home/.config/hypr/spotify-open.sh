#!/bin/sh
# Open Spotify: bring back the hidden window if it is running (Super+C only hides it).
hyprctl eval 'ShowSpotify()' >/dev/null
# Start it when there is no window, or pass on a spotify: link.
if [ $# -gt 0 ] || ! hyprctl clients -j | grep -qi '"class": "spotify"'; then
    exec spotify-launcher "$@"
fi
