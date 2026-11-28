#!/bin/sh
LOG_FILE="/tmp/cam_subnet.log"
PING_WAIT=1
PING_CNT=1

add_subnet() {
    local ip="$1"
    local net="${ip%.*}.0/24"
    if ! grep -q "$net" "$LOG_FILE"; then
        route add -net "$net" gw "$ip"
        echo "[$(date)] 添加路由：$net 网关 $ip" >> "$LOG_FILE"
        echo "$net $ip" >> "$LOG_FILE"
    fi
}

clean_routes() {
    [ ! -f "$LOG_FILE" ] && return
    local TMPLOG=$(mktemp)
    while read -r net gwip; do
        [ -z "$net" ] && continue
        if ping -W $PING_WAIT -c $PING_CNT "$gwip" >/dev/null 2>&1; then
            echo "$net $gwip" >> "$TMPLOG"
        else
            echo "[$(date)] 网关 $gwip 失联，删除路由 $net"
            route del -net "$net" gw "$gwip" 2>/dev/null
        fi
    done < "$LOG_FILE"
    mv "$TMPLOG" "$LOG_FILE"
}

(
while true; do
    sleep 300
    clean_routes
done
) &

ip monitor neigh | while read -r line; do
    if echo "$line" | grep -q "REACHABLE"; then
        cam_ip=$(echo "$line" | awk '{print $1}')
        echo "$cam_ip" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' && add_subnet "$cam_ip"
    fi
done
