#!/bin/bash
# Action menu for the single right-hand pill.

CHOICE=$(printf 'Sound settings\nBrightness +\nBrightness -\nNetwork settings\nSystem monitor\nOpen disk\nCalendar\nPower menu\n' | \
    rofi -dmenu -i -p 'System')

case "$CHOICE" in
    'Sound settings')   pavucontrol ;;
    'Brightness +')     /home/avilash/.config/tint2/scripts/brightness.sh up ;;
    'Brightness -')     /home/avilash/.config/tint2/scripts/brightness.sh down ;;
    'Network settings') nm-connection-editor ;;
    'System monitor')   alacritty -e top ;;
    'Open disk')        xdg-open / ;;
    'Calendar')         /home/avilash/.config/tint2/scripts/popup_calendar.py ;;
    'Power menu')       /home/avilash/.config/tint2/scripts/powermenu.sh ;;
esac
