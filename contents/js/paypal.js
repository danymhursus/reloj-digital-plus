/*
 * Enlaces de apoyo voluntario mediante PayPal.Me.
 *
 * La dirección base y los importes sugeridos viven aquí para que la página de
 * configuración, las pruebas y cualquier futura integración construyan siempre
 * la misma URL. No se hacen consultas de red ni se procesan pagos en el widget:
 * solo se entrega una URL HTTPS al navegador predeterminado.
 */

.pragma library

var PAYPAL_BASE_URL = "https://paypal.me/danursus";
var MONEDA_POR_DEFECTO = "MXN";
var MONEDAS_PERMITIDAS = ["MXN", "USD", "EUR"];
var IMPORTES_SUGERIDOS = {
    MXN: [50, 100, 200],
    USD: [3, 5, 10],
    EUR: [3, 5, 10]
};

function normalizarMoneda(moneda) {
    const valor = String(moneda === null || moneda === undefined
                         ? MONEDA_POR_DEFECTO : moneda)
            .trim().toUpperCase();
    return MONEDAS_PERMITIDAS.indexOf(valor) >= 0 ? valor : "";
}

function formatearImporte(importe) {
    if (typeof importe !== "number" && typeof importe !== "string")
        return "";
    const numero = Number(importe);
    if (!isFinite(numero) || numero <= 0)
        return "";
    let texto = numero.toFixed(2);
    // Los enlaces oficiales de 50/100/200 MXN no llevan ceros decimales.
    texto = texto.replace(/\.00$/, "").replace(/(\.\d)0$/, "$1");
    if (texto === "0")
        return "";
    return texto;
}

/**
 * URL de aportación. Sin importe devuelve la dirección base para que la persona
 * indique la cantidad en PayPal. Devuelve cadena vacía si la moneda o el
 * importe no son válidos.
 */
function urlAporte(importe, moneda) {
    const divisa = normalizarMoneda(moneda);
    if (divisa.length === 0)
        return "";
    if (importe === null || importe === undefined)
        return PAYPAL_BASE_URL;
    const texto = formatearImporte(importe);
    if (texto.length === 0)
        return "";
    return PAYPAL_BASE_URL + "/" + texto + divisa;
}

function importesSugeridos(moneda) {
    const divisa = normalizarMoneda(moneda);
    if (divisa.length === 0)
        return [];
    return IMPORTES_SUGERIDOS[divisa].slice();
}
