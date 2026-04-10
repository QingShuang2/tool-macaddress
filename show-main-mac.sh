#!/bin/bash

set -u

print_and_pause() {
    printf '%s\n' "$1"
    printf 'Press Enter to continue . . . '
    read -r _
}

get_mac_for_interface() {
    ifconfig "$1" 2>/dev/null | awk '/ether / { print $2; exit }'
}

is_active_interface() {
    ifconfig "$1" 2>/dev/null | awk '/status: active/ { found=1 } END { exit(found ? 0 : 1) }'
}

is_physical_interface() {
    networksetup -listallhardwareports 2>/dev/null | awk -v iface="$1" '
        $1 == "Device:" && $2 == iface { found=1 }
        END { exit(found ? 0 : 1) }
    '
}

find_service_order_interfaces() {
    networksetup -listnetworkserviceorder 2>/dev/null | awk -F'Device: |\)' '
        /Device: / { print $2 }
    '
}

main_mac=""
default_interface="$(route -n get default 2>/dev/null | awk '/interface: / { print $2; exit }')"

if [ -n "$default_interface" ] && is_physical_interface "$default_interface" && is_active_interface "$default_interface"; then
    main_mac="$(get_mac_for_interface "$default_interface")"
fi

if [ -z "$main_mac" ]; then
    while IFS= read -r iface; do
        [ -n "$iface" ] || continue

        if is_physical_interface "$iface" && is_active_interface "$iface"; then
            main_mac="$(get_mac_for_interface "$iface")"
            [ -n "$main_mac" ] && break
        fi
    done < <(find_service_order_interfaces)
fi

if [ -z "$main_mac" ]; then
    while IFS= read -r iface; do
        [ -n "$iface" ] || continue

        if is_active_interface "$iface"; then
            main_mac="$(get_mac_for_interface "$iface")"
            [ -n "$main_mac" ] && break
        fi
    done < <(networksetup -listallhardwareports 2>/dev/null | awk '/Device: / { print $2 }')
fi

if [ -n "$main_mac" ]; then
    print_and_pause "Main MAC Address: $main_mac"
    exit 0
fi

print_and_pause "No active physical network adapter was found."
exit 1