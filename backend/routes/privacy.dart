import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final lang = context.request.headers['Accept-Language'] ?? '';
  final isSpanish = lang.toLowerCase().startsWith('es');

  return isSpanish ? _spanish() : _english();
}

Response _english() => Response(
  headers: {'Content-Type': 'text/html; charset=utf-8'},
  body: '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Privacy Policy — Where To Fly</title>
  <style>
    body { font-family: system-ui, sans-serif; max-width: 720px; margin: 2rem auto; padding: 0 1.5rem; line-height: 1.6; color: #1a1a1a; }
    h1 { font-size: 1.75rem; margin-bottom: 0.25rem; }
    h2 { font-size: 1.15rem; margin-top: 2rem; }
    p, li { font-size: 0.97rem; }
    a { color: #0057b8; }
    .updated { color: #666; font-size: 0.875rem; margin-bottom: 2rem; }
  </style>
</head>
<body>
  <h1>Privacy Policy</h1>
  <p class="updated">Last updated: December 31, 2026</p>

  <p><strong>Where To Fly</strong> ("the app") is developed by Tomás Sasovsky. The app has no accounts, no ads and no trackers. This policy explains what leaves your phone when you use it, and why.</p>

  <h2>1. What the app sends</h2>
  <ul>
    <li><strong>The points you check</strong> — when you tap the map, choose a search result or use your location, the coordinates of that point go to our server. It uses them to find the address and the weather there.</li>
    <li><strong>Your searches</strong> — the text you type in the search bar goes to our server to find places.</li>
    <li><strong>The part of the map you look at</strong> — the map images come straight from the Instituto Geográfico Nacional (IGN) of Argentina, which receives the request and your IP address.</li>
  </ul>
  <p>We do not link any of this to your name, email address or a device identifier. The app does not ask for them.</p>

  <h2>2. Your location</h2>
  <p>The app reads the location of your phone only while it is open, when you ask it to check where you are and you gave it permission. It does not follow you in the background. That point is then handled like any other point you check. You can remove the permission in the settings of your phone and keep using the app.</p>

  <h2>3. What stays on your phone</h2>
  <p>Your permit, flight settings, language, theme, recent addresses and a copy of the zones are saved on your phone. Deleting the app deletes them.</p>

  <h2>4. What our server keeps</h2>
  <p>The server keeps the weather of a point in memory for a short time, without who asked for it. Like any web server, it can keep technical logs with IP addresses and requests, which can include coordinates or search text. We use them only to fix faults and stop abuse.</p>

  <h2>5. Who else receives data</h2>
  <p>We do not sell data. Our server asks <a href="https://open-meteo.com/">Open-Meteo</a> for the forecast and sends it the coordinates of the point, but not your IP address. IGN receives the map requests described in section 1. Links in the app open other websites, which have their own policies.</p>

  <h2>6. Security</h2>
  <p>The app connects to our server with HTTPS.</p>

  <h2>7. Your rights</h2>
  <p>You can ask for access to, correction of or deletion of your personal data by writing to <a href="mailto:tomas@aquiles.dev">tomas@aquiles.dev</a>. We answer within 30 days. In Argentina, the Agencia de Acceso a la Información Pública supervises Law 25.326 on personal data.</p>

  <h2>8. Children</h2>
  <p>The app is not directed at children under 13.</p>

  <h2>9. Changes and contact</h2>
  <p>The current version of this policy is always at <a href="https://dondevolar.aquiles.dev/privacy">dondevolar.aquiles.dev/privacy</a>. Questions: <a href="mailto:tomas@aquiles.dev">tomas@aquiles.dev</a>.</p>
</body>
</html>''',
);

Response _spanish() => Response(
  headers: {'Content-Type': 'text/html; charset=utf-8'},
  body: '''
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Política de Privacidad — Dónde Vuelo</title>
  <style>
    body { font-family: system-ui, sans-serif; max-width: 720px; margin: 2rem auto; padding: 0 1.5rem; line-height: 1.6; color: #1a1a1a; }
    h1 { font-size: 1.75rem; margin-bottom: 0.25rem; }
    h2 { font-size: 1.15rem; margin-top: 2rem; }
    p, li { font-size: 0.97rem; }
    a { color: #0057b8; }
    .updated { color: #666; font-size: 0.875rem; margin-bottom: 2rem; }
  </style>
</head>
<body>
  <h1>Política de Privacidad</h1>
  <p class="updated">Última actualización: 31 de diciembre de 2026</p>

  <p><strong>Dónde Vuelo</strong> ("la app") es desarrollada por Tomás Sasovsky. La app no tiene cuentas, publicidad ni rastreadores. Esta política explica qué sale de tu teléfono cuando la usás, y para qué.</p>

  <h2>1. Qué envía la app</h2>
  <ul>
    <li><strong>Los puntos que consultás</strong> — cuando tocás el mapa, elegís un resultado de búsqueda o usás tu ubicación, las coordenadas de ese punto van a nuestro servidor, que las usa para buscar la dirección y el clima.</li>
    <li><strong>Tus búsquedas</strong> — el texto que escribís en el buscador va a nuestro servidor para encontrar lugares.</li>
    <li><strong>La parte del mapa que mirás</strong> — las imágenes del mapa vienen directamente del Instituto Geográfico Nacional (IGN), que recibe el pedido y tu dirección IP.</li>
  </ul>
  <p>No vinculamos nada de esto con tu nombre, tu correo ni un identificador de tu dispositivo. La app no te los pide.</p>

  <h2>2. Tu ubicación</h2>
  <p>La app lee la ubicación del teléfono solo mientras está abierta, cuando le pedís consultar dónde estás y le diste permiso. No te sigue en segundo plano. Después, ese punto se trata como cualquier otro que consultes. Podés quitar el permiso en los ajustes del teléfono y seguir usando la app.</p>

  <h2>3. Qué queda en tu teléfono</h2>
  <p>Tu permiso, los datos de tu vuelo, el idioma, el tema, las direcciones recientes y una copia de las zonas se guardan en tu teléfono. Si borrás la app, se borran.</p>

  <h2>4. Qué guarda nuestro servidor</h2>
  <p>El servidor guarda en memoria por poco tiempo el clima de un punto, sin registrar quién lo pidió. Como cualquier servidor web, puede guardar registros técnicos con direcciones IP y pedidos, que pueden incluir coordenadas o textos de búsqueda. Los usamos solo para corregir fallas y frenar abusos.</p>

  <h2>5. Quién más recibe datos</h2>
  <p>No vendemos datos. Nuestro servidor le pide el pronóstico a <a href="https://open-meteo.com/">Open-Meteo</a> y le envía las coordenadas del punto, pero no tu dirección IP. El IGN recibe los pedidos de mapas descritos en la sección 1. Los enlaces de la app abren otros sitios, que tienen sus propias políticas.</p>

  <h2>6. Seguridad</h2>
  <p>La app se conecta a nuestro servidor con HTTPS.</p>

  <h2>7. Tus derechos</h2>
  <p>Podés pedir acceso, corrección o eliminación de tus datos personales escribiendo a <a href="mailto:tomas@aquiles.dev">tomas@aquiles.dev</a>. Respondemos en un plazo de 30 días. En Argentina, la Agencia de Acceso a la Información Pública es el órgano de control de la Ley 25.326 de protección de datos personales.</p>

  <h2>8. Menores de edad</h2>
  <p>La app no está dirigida a menores de 13 años.</p>

  <h2>9. Cambios y contacto</h2>
  <p>La versión vigente de esta política está siempre en <a href="https://dondevolar.aquiles.dev/privacy">dondevolar.aquiles.dev/privacy</a>. Consultas: <a href="mailto:tomas@aquiles.dev">tomas@aquiles.dev</a>.</p>
</body>
</html>''',
);
