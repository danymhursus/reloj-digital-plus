#!/usr/bin/env bash
#
# Genera el paquete para subir al KDE Store: ../dist/org.daniel.relojplus-<versión>.tar.gz
#
# Incluye solo lo que el widget necesita en tiempo de ejecución: metadata.json,
# contents/ y la licencia. Deja fuera las pruebas, las herramientas y las capturas.
#
# Ojo: contents/js/festivosKde.js se sustituye por uno vacío en el paquete, porque
# los festivos de KDE son de la región de cada equipo y se generan al instalar.
#
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(python3 -c "import json;print(json.load(open('$SRC/metadata.json'))['KPlugin']['Version'])")"
NOMBRE="org.daniel.relojplus"
# Fuera de la carpeta del widget, para que no acabe dentro del paquete instalado.
DESTINO="$(dirname "$SRC")/dist"
TRABAJO="$(mktemp -d)"
trap 'rm -rf "$TRABAJO"' EXIT

mkdir -p "$DESTINO" "$TRABAJO/$NOMBRE"

cp "$SRC/metadata.json" "$TRABAJO/$NOMBRE/"
cp "$SRC/LICENSE" "$TRABAJO/$NOMBRE/"
cp "$SRC/README.md" "$TRABAJO/$NOMBRE/"
cp -r "$SRC/contents" "$TRABAJO/$NOMBRE/"

# Los calendarios propios se generan desde el manifiesto y se incrustan en el
# paquete. El widget no necesita la carpeta fuente en tiempo de ejecución.
python3 "$SRC/tools/generar_calendarios.py" \
    --manifiesto "$SRC/calendarios/manifiesto.json" \
    --salida "$TRABAJO/$NOMBRE/contents/js/calendariosPropios.js"

# Los festivos de KDE son por región: en el paquete van vacíos.
cat > "$TRABAJO/$NOMBRE/contents/js/festivosKde.js" <<'JS'
/*
 * Festivos y conmemoraciones de la región de KDE del equipo.
 *
 * Este fichero se genera al instalar, con tools/kde_festivos.py, que lee la
 * región configurada en KDE de cada equipo. En el paquete va vacío para no
 * imponer los festivos de ningún país.
 */

.pragma library

var region = "";
var entradas = [];
JS

# Traducciones compiladas, dentro del paquete (contents/locale es donde Plasma las busca).
if compgen -G "$SRC/po/*.po" >/dev/null 2>&1 && command -v msgfmt >/dev/null 2>&1; then
    for f in "$SRC"/po/*.po; do
        idioma="$(basename "$f" .po)"
        mkdir -p "$TRABAJO/$NOMBRE/contents/locale/$idioma/LC_MESSAGES"
        msgfmt -o "$TRABAJO/$NOMBRE/contents/locale/$idioma/LC_MESSAGES/plasma_applet_$NOMBRE.mo" "$f"
    done
    echo "  traducciones incluidas: $(ls "$TRABAJO/$NOMBRE/contents/locale" | tr '\n' ' ')"
fi

# Nada de pruebas, herramientas ni capturas dentro del paquete.
rm -rf "$TRABAJO/$NOMBRE/contents/"*/__pycache__ 2>/dev/null || true

PAQUETE="$DESTINO/$NOMBRE-$VERSION.tar.gz"
tar -czf "$PAQUETE" -C "$TRABAJO" "$NOMBRE"
echo "✓ $PAQUETE"
echo "  $(du -h "$PAQUETE" | cut -f1) — $(tar -tzf "$PAQUETE" | wc -l) entradas"
