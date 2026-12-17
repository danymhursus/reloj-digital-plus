#!/usr/bin/env bash
#
# Instala (o actualiza) el plasmoid Reloj Digital+ en el perfil del usuario.
#
#   ./install.sh            instala o actualiza
#   ./install.sh --reload   además reinicia plasmashell
#
set -euo pipefail

ID="org.daniel.relojplus"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DESTINO_PAQUETE="$HOME/.local/share/plasma/plasmoids/$ID"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "ERROR: no se encontró kpackagetool6 (paquete plasma-workspace)." >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet -s "$ID" >/dev/null 2>&1; then
    echo "→ Actualizando $ID"
    kpackagetool6 -t Plasma/Applet -u "$SRC"
else
    echo "→ Instalando $ID"
    kpackagetool6 -t Plasma/Applet -i "$SRC"
fi

# Los festivos de KDE se generan en la copia instalada, para la región de este
# equipo: el widget no está hecho para ningún país y el repositorio guarda una
# plantilla vacía. Si falla (por ejemplo, sin kholidays), se avisa y se sigue: el
# widget funciona igual, solo sin esa fuente.
FESTIVOS="$DESTINO_PAQUETE/contents/js/festivosKde.js"
if command -v python3 >/dev/null 2>&1; then
    if python3 "$SRC/tools/kde_festivos.py" --salida "$FESTIVOS"; then
        :
    else
        echo "AVISO: no se han podido generar los festivos de KDE; se instala con la plantilla vacía." >&2
    fi
else
    echo "AVISO: no hay python3; se instala sin los festivos de KDE." >&2
fi

# Los calendarios propios se validan y se incrustan en un módulo QML. QML puro
# no puede leer archivos locales, así que esta generación sustituye al acceso
# directo en tiempo de ejecución.
PROPIOS="$DESTINO_PAQUETE/contents/js/calendariosPropios.js"
if command -v python3 >/dev/null 2>&1; then
    if python3 "$SRC/tools/generar_calendarios.py" \
            --manifiesto "$SRC/calendarios/manifiesto.json" \
            --salida "$PROPIOS"; then
        :
    else
        echo "AVISO: no se han podido generar los calendarios propios; se instala con la plantilla vacía." >&2
    fi
else
    echo "AVISO: no hay python3; se instala sin los calendarios propios." >&2
fi

# Traducciones: si hay ficheros .po se compilan dentro del paquete instalado, que
# es donde Plasma busca las de un widget de terceros.
DESTINO_LOCALE="$DESTINO_PAQUETE/contents/locale"
if compgen -G "$SRC/po/*.po" >/dev/null 2>&1; then
    if command -v msgfmt >/dev/null 2>&1; then
        for f in "$SRC"/po/*.po; do
            idioma="$(basename "$f" .po)"
            mkdir -p "$DESTINO_LOCALE/$idioma/LC_MESSAGES"
            if ! msgfmt -o "$DESTINO_LOCALE/$idioma/LC_MESSAGES/plasma_applet_$ID.mo" "$f"; then
                echo "AVISO: la traducción $idioma no compila; se omite." >&2
                rm -f "$DESTINO_LOCALE/$idioma/LC_MESSAGES/plasma_applet_$ID.mo"
            fi
        done
        echo "→ Traducciones instaladas: $(ls "$DESTINO_LOCALE" | tr '\n' ' ')"
    else
        echo "AVISO: hay traducciones pero falta msgfmt (paquete gettext)." >&2
    fi
else
    rm -rf "$DESTINO_LOCALE" 2>/dev/null || true
fi

echo "✓ Listo. Añádelo con: clic derecho en el panel → Añadir widgets → «Reloj Digital+»"

if [[ "${1:-}" == "--reload" ]]; then
    echo "→ Reiniciando plasmashell"
    if systemctl --user list-unit-files 2>/dev/null | grep -q '^plasma-plasmashell'; then
        systemctl --user restart plasma-plasmashell.service
    else
        # Sin systemd: cerrar y arrancar. `plasmashell --replace` puede dejar la
        # sesión sin panel si el proceso viejo no suelta el nombre de D-Bus.
        pkill -x plasmashell 2>/dev/null || true
        sleep 1
        setsid plasmashell >/dev/null 2>&1 &
    fi
fi
