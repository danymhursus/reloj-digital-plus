#!/usr/bin/env bash
#
# Extrae los textos traducibles del widget a po/plasma_applet_org.daniel.relojplus.pot
#
# Los textos ya están envueltos en i18n() (y familia). Este script los recoge para
# que se puedan traducir; las traducciones van en po/<idioma>.po y el instalador
# las compila a contents/locale/<idioma>/LC_MESSAGES/, que es donde Plasma las
# busca para un widget de terceros.
#
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOMINIO="plasma_applet_org.daniel.relojplus"

cd "$SRC"
mkdir -p po

xgettext \
    --from-code=UTF-8 \
    --language=C++ \
    --keyword=i18n:1 \
    --keyword=i18nc:1c,2 \
    --keyword=i18np:1,2 \
    --keyword=i18ncp:1c,2,3 \
    --add-comments=TRANSLATORS \
    --package-name="Reloj Digital+" \
    --msgid-bugs-address="daniel@example.org" \
    --output="po/$DOMINIO.pot" \
    $(find contents -name "*.qml" | sort)

echo "✓ po/$DOMINIO.pot — $(grep -c '^msgid ' "po/$DOMINIO.pot") textos"
echo "  Para traducirlo: cp po/$DOMINIO.pot po/en.po  y traducir en un editor de .po"
echo "  (o subirlo a Weblate). El instalador compila los po/ que encuentre."
