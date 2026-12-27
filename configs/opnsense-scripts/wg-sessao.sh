#!/bin/sh
LIMITE=180
ESTADO=/var/run/wg-sessao.estado
MAPA=/usr/local/etc/wg-sessao.mapa
AGORA=$(date +%s)
touch "$ESTADO"
wg show wg0 latest-handshakes | while read CHAVE TS; do
  UTIL=$(grep "^$CHAVE " "$MAPA" | cut -d" " -f2)
  [ -z "$UTIL" ] && UTIL=desconhecido
  EP=$(wg show wg0 endpoints | grep "^$CHAVE" | cut -f2)
  EPIP=${EP%:*}
  if [ "$TS" -gt 0 ] && [ $((AGORA-TS)) -lt $LIMITE ]; then NOVO=up; else NOVO=down; fi
  LINHA=$(grep "^$CHAVE " "$ESTADO")
  ANT=$(echo "$LINHA" | cut -d" " -f2)
  EPANT=$(echo "$LINHA" | cut -d" " -f3)
  [ -z "$ANT" ] && ANT=down
  if [ "$NOVO" != "$ANT" ]; then
    logger -t wireguard -p local0.notice "SESSAO utilizador=$UTIL estado=$NOVO chave=$CHAVE endpoint=$EP"
  elif [ "$NOVO" = up ] && [ -n "$EPANT" ] && [ "$EPIP" != "$EPANT" ]; then
    logger -t wireguard -p local0.notice "SESSAO utilizador=$UTIL estado=endpoint_alterado chave=$CHAVE endpoint=$EP endpoint_anterior=$EPANT"
  fi
  grep -v "^$CHAVE " "$ESTADO" > "$ESTADO.tmp"
  echo "$CHAVE $NOVO $EPIP" >> "$ESTADO.tmp"
  mv "$ESTADO.tmp" "$ESTADO"
done
