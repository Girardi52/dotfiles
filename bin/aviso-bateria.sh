#!/bin/bash
LIMITE_ALTO=90
LIMITE_BAIXO=30
BAT=$(ls -d /sys/class/power_supply/BAT* | head -1)
NIVEL=$(cat "$BAT/capacity")
STATUS=$(cat "$BAT/status")
FLAG_ALTO=/tmp/aviso-bateria-alto
FLAG_BAIXO=/tmp/aviso-bateria-baixo

# Aviso de carga alta
if [ "$STATUS" = "Charging" ] && [ "$NIVEL" -ge "$LIMITE_ALTO" ]; then
    if [ ! -f "$FLAG_ALTO" ]; then
        notify-send -u critical -i battery-full "🔋 Bateria em ${NIVEL}%" "Pode desconectar o carregador."
        touch "$FLAG_ALTO"
    fi
elif [ "$STATUS" != "Charging" ]; then
    rm -f "$FLAG_ALTO"
fi

# Aviso de bateria baixa
if [ "$STATUS" = "Discharging" ] && [ "$NIVEL" -le "$LIMITE_BAIXO" ]; then
    if [ ! -f "$FLAG_BAIXO" ]; then
        notify-send -u critical -i battery-low "🪫 Bateria em ${NIVEL}%" "Conecte o carregador."
        touch "$FLAG_BAIXO"
    fi
elif [ "$STATUS" != "Discharging" ]; then
    rm -f "$FLAG_BAIXO"
fi
