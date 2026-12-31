// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Dónde Volar · Argentina';

  @override
  String get yourPermission => 'Tu permiso';

  @override
  String get permissionsAndResources => 'Permisos y recursos';

  @override
  String get verdictAllowed => 'Podés volar acá';

  @override
  String get verdictAllowedWithPermission => 'Podés volar con tu permiso';

  @override
  String get verdictNotAllowed => 'No podés volar acá';

  @override
  String get verdictUncertain => 'No estamos seguros';

  @override
  String get uncertainReasonsHeading => 'Por qué no estamos seguros';

  @override
  String get reasonZoneDataUnavailable =>
      'No hay datos de zonas disponibles; no podemos confirmar que el punto esté libre.';

  @override
  String get checkingNotams => 'Consultando avisos temporales…';

  @override
  String get checkingNotamsBody => 'NOTAM publicados por ANAC';

  @override
  String get weatherLoadingBody => 'Viento y alertas de tormenta';

  @override
  String get weatherReasonWindUnknown => 'Sin datos de viento para este lugar';

  @override
  String get weatherReasonAlertsNotChecked =>
      'Viento favorable. Alertas de tormenta sin consultar.';

  @override
  String get reasonNotamsNotChecked =>
      'No pudimos leer los avisos temporales (NOTAM). Consultalos en ANAC antes de volar.';

  @override
  String get reasonZoneDataOutdated =>
      'Los datos de zonas están desactualizados y no podemos confirmar esta respuesta. Consultá la AIP y los NOTAM antes de volar.';

  @override
  String get socialVerdictUnavailable => 'Veredicto no disponible';

  @override
  String get coversZone => 'Tu permiso cubre esta zona';

  @override
  String get notCoversZone => 'Tu permiso no cubre esta zona';

  @override
  String get howToRequest => 'Cómo solicitar permiso';

  @override
  String get recommendedPermitGuide => 'Recomendado para este punto';

  @override
  String get resourcesTitle => 'Permisos y recursos';

  @override
  String get resourcesIntro =>
      'Cómo solicitar cada permiso en Argentina. La fuente válida es ANAC.';

  @override
  String get locateMe => 'Usar mi ubicación';

  @override
  String couldNotOpen(Object url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get locationServiceDisabled =>
      'El servicio de ubicación está desactivado. Activalo e intentá de nuevo.';

  @override
  String get locationPermissionDenied => 'Permiso de ubicación denegado.';

  @override
  String get locationPermissionDeniedForever =>
      'Permiso de ubicación denegado permanentemente. Habilitalo en la configuración del sistema.';

  @override
  String get locationUnavailable => 'No se pudo obtener tu ubicación.';

  @override
  String get outsideArgentina =>
      'Este punto puede estar fuera de Argentina. Los datos de zonas pueden estar incompletos o no estar disponibles.';

  @override
  String get searchHint => 'Ciudad o dirección';

  @override
  String get searchNoResults => 'No se encontraron resultados.';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get settings => 'Ajustes';

  @override
  String get attributions => 'Licencias y atribuciones';

  @override
  String get attributionsSubtitle => 'Mapa, clima y paquetes de código abierto';

  @override
  String get theme => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get cancel => 'Cancelar';

  @override
  String get flightModality => 'Modalidad de vuelo';

  @override
  String modalityRequires(Object modality, Object category) {
    return '$modality requiere $category.';
  }

  @override
  String get done => 'Listo';

  @override
  String get sponsorMe => 'Invitame un cafecito';

  @override
  String get sponsorMeDescription => 'Apoyá el desarrollo en Cafecito.';

  @override
  String get creditsDevelopedBy => 'Desarrollado por Tomás Sasovsky';

  @override
  String get creditsWebsite => 'Sitio web';

  @override
  String get creditsGithub => 'GitHub';

  @override
  String get permRecreational => 'Recreativo / sin licencia';

  @override
  String get permRegistered => 'Piloto registrado ANAC';

  @override
  String get permCommercial => 'Autorizado / comercial';

  @override
  String get permSpecial => 'Permiso especial por zona';

  @override
  String get permRecreationalShort => 'Recreativo';

  @override
  String get permRegisteredShort => 'Registrado';

  @override
  String get permCommercialShort => 'Comercial';

  @override
  String get permSpecialShort => 'Permiso';

  @override
  String get anacAbierta => 'Categoría Abierta';

  @override
  String get anacAbiertaReg => 'Categoría Abierta (registrado)';

  @override
  String get anacEspecifica => 'Categoría Específica';

  @override
  String get anacCaseByCase => 'Autorización caso por caso';

  @override
  String get modVlos => 'Vuelo visual (VLOS)';

  @override
  String get modVlosDesc =>
      'Dentro del alcance visual del piloto, de día. Es la operación base de la Categoría Abierta.';

  @override
  String get modEvlos => 'Visual extendido (EVLOS)';

  @override
  String get modEvlosDesc =>
      'Alcance visual asistido por observadores. Requiere operador registrado.';

  @override
  String get modBvlos => 'BVLOS / FPV';

  @override
  String get modBvlosDesc =>
      'Más allá del alcance visual (incluye FPV inmersivo sin observador). Requiere autorización operacional (Categoría Específica).';

  @override
  String get modNight => 'Vuelo nocturno';

  @override
  String get modNightDesc =>
      'Operación de noche. Requiere autorización operacional (Categoría Específica).';

  @override
  String get modOverPeople => 'Sobre personas';

  @override
  String get modOverPeopleDesc =>
      'Vuelo sobre personas o aglomeraciones. Requiere autorización operacional (Categoría Específica).';

  @override
  String get zcControlled => 'Espacio aéreo controlado';

  @override
  String get zcProhibited => 'Zona prohibida';

  @override
  String get zcRestricted => 'Zona restringida';

  @override
  String get zcPark => 'Área natural protegida';

  @override
  String get zcInfra => 'Infraestructura crítica';

  @override
  String get zcOpen => 'Zona abierta';

  @override
  String get resRecSummary =>
      'Para vuelo recreativo en Categoría Abierta no necesitás licencia. Los drones de menos de 250 g están prácticamente desregulados. Respetá VLOS, día, máximo 122 m y lejos de personas.';

  @override
  String get resRegSummary =>
      'Inscribite como operador en ANAC. El registro habilita la operación plena en Categoría Abierta y es el primer paso para pedir autorizaciones de la Categoría Específica.';

  @override
  String get resComSummary =>
      'Para operaciones comerciales o de mayor riesgo (Categoría Específica) necesitás una autorización operacional de ANAC: evaluación de riesgo (SORA) y manual de operaciones.';

  @override
  String get resSpecSummary =>
      'Para volar en espacio aéreo controlado, cerca de un aeródromo o helipuerto, o en un área restringida necesitás un permiso caso por caso, aunque tengas autorización comercial.';

  @override
  String get r1Title => 'Marco normativo de drones (ANAC)';

  @override
  String get r1Desc =>
      'Resumen oficial de la Resolución 550/2025 y la RAAC 100.';

  @override
  String get r2Title => 'Reglas básicas de operación';

  @override
  String get r2Desc =>
      'VLOS, de día, hasta 122 m sobre el terreno, sin sobrevolar personas ni aglomeraciones.';

  @override
  String get r3Title => 'RPA / RPAS — trámites ANAC';

  @override
  String get r3Desc =>
      'Página oficial de aeronaves pilotadas a distancia: registro y requisitos.';

  @override
  String get r4Title => 'Trámites a Distancia (TAD)';

  @override
  String get r4Desc =>
      'Plataforma del Estado para iniciar trámites de registro y habilitación en línea.';

  @override
  String get r5Title => 'Autorización operacional (Categoría Específica)';

  @override
  String get r5Desc =>
      'Requisitos para vuelo nocturno, urbano o BVLOS. Se gestiona ante ANAC.';

  @override
  String get r6Title => 'Contactar a ANAC';

  @override
  String get r6Desc =>
      'Consultas sobre habilitaciones y autorizaciones operacionales.';

  @override
  String get r7Title => 'Espacio aéreo controlado (ATC)';

  @override
  String get r7Desc =>
      'Coordinación con el control de tránsito aéreo del aeropuerto.';

  @override
  String get r8Title => 'Áreas naturales protegidas (APN)';

  @override
  String get r8Desc =>
      'Permiso de la Administración de Parques Nacionales para volar en parques nacionales.';

  @override
  String get r9Title => 'NOTAM / AIP';

  @override
  String get r9Desc =>
      'Consultá avisos a aviadores y la publicación de información aeronáutica antes de cada vuelo.';

  @override
  String get plannedAltitude => 'Altitud prevista';

  @override
  String get plannedAltitudeHintOpen =>
      'La Categoría Abierta llega hasta 122 m. También cuentan las zonas que cruzás al subir.';

  @override
  String get plannedAltitudeHintExtended =>
      'Por encima de 122 m necesitás una autorización de Categoría Específica de ANAC, o un permiso escrito que indique tu altitud máxima.';

  @override
  String altitudeMeters(String meters) {
    return '$meters m AGL';
  }

  @override
  String get zoneVerticalUnknown => 'Se considera activa a toda altitud.';

  @override
  String zoneVerticalRangeAgl(Object lower, Object upper) {
    return '$lower–$upper m sobre el terreno';
  }

  @override
  String zoneVerticalFloorAgl(Object lower) {
    return 'Desde $lower m sobre el terreno';
  }

  @override
  String zoneVerticalCeilingAgl(Object upper) {
    return 'Hasta $upper m sobre el terreno';
  }

  @override
  String zoneVerticalFloorMsl(Object lower) {
    return 'Desde unos $lower m sobre el nivel del mar';
  }

  @override
  String zoneVerticalCeilingMsl(Object upper) {
    return 'Hasta unos $upper m sobre el nivel del mar';
  }

  @override
  String get zonesSkippedByAltitude => 'Zonas fuera de tu altitud';

  @override
  String get mslGroundElevationDisclaimer =>
      'Las alturas sobre el nivel del mar se comparan como si el suelo estuviera al nivel del mar. En la montaña el resultado puede ser incorrecto; consultá la AIP.';

  @override
  String get flightNotPossibleHere =>
      'Ninguna autorización habitual permite volar acá.';

  @override
  String get controlledAirspaceCoordination =>
      'Coordiná con ATC antes de volar. Tu autorización no reemplaza la de la torre.';

  @override
  String get permCommercialConfigHint =>
      'Categoría Específica. No reemplaza el permiso de ATC ni el del lugar.';

  @override
  String get permSpecialConfigHint => 'Ya tenés aprobación para este lugar.';

  @override
  String get authLoginTitle => 'Iniciar sesión';

  @override
  String get authSignUpTitle => 'Crear cuenta';

  @override
  String get authSignUpPrompt => '¿No tenés cuenta? Registrate';

  @override
  String get authEmail => 'Correo';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authHandle => 'Usuario';

  @override
  String get authDisplayName => 'Nombre visible';

  @override
  String get authAccount => 'Cuenta';

  @override
  String get authLogOut => 'Cerrar sesión';

  @override
  String get authLogIn => 'Iniciar sesión';

  @override
  String get authLoginFailed =>
      'No se pudo iniciar sesión. Revisá tus datos y la conexión.';

  @override
  String get authContinueWithoutAccount => 'Continuar sin cuenta';

  @override
  String get splashLoading => 'Cargando zonas…';

  @override
  String weatherWind(Object speed, Object gust) {
    return 'Viento $speed m/s · ráfagas $gust m/s';
  }

  @override
  String get weatherDisclaimer =>
      'Solo orientativo. La responsabilidad es del piloto según la RAAC 100.';

  @override
  String get weatherReasonSmnAlert => 'Alerta meteorológica activa (SMN)';

  @override
  String get weatherReasonWindHigh => 'Viento demasiado fuerte para volar';

  @override
  String get weatherReasonWindElevated => 'Viento fuerte para drones livianos';

  @override
  String get weatherReasonWindModerate => 'Precaución: viento moderado';

  @override
  String get weatherReasonFavorable => 'Condiciones favorables';

  @override
  String get mapWindOverlayToggle => 'Mostrar ráfagas de viento';

  @override
  String get mapWindLegendTitle => 'Ráfagas de viento (10 m)';

  @override
  String get weatherLoading => 'Cargando clima…';

  @override
  String get weatherFetchFailed =>
      'La respuesta sobre las zonas sigue valiendo.';

  @override
  String get weatherNetworkTimeout =>
      'El clima tardó demasiado. Probá de nuevo en un momento.';

  @override
  String get weatherRateLimited =>
      'El servicio de clima está saturado. Esperá un minuto y probá de nuevo.';

  @override
  String get weatherUpstreamUnavailable =>
      'El servicio de clima no responde. La respuesta sobre las zonas sigue valiendo.';

  @override
  String zoneFeedStale(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Los datos de zonas son del $dateString. Hasta que se actualicen, la app no puede confirmar que un lugar esté libre.';
  }

  @override
  String get zoneFeedStaleUnknownDate =>
      'No sabemos de cuándo son los datos de zonas. Hasta que se actualicen, la app no puede confirmar que un lugar esté libre.';

  @override
  String get weatherAlertsTitle => 'Alertas meteorológicas';

  @override
  String get weatherAlertSave => 'Alertarme acá';

  @override
  String get weatherAlertSaved => 'Alerta meteorológica guardada.';

  @override
  String get weatherAlertLabel => 'Nombre del lugar';

  @override
  String get weatherAlertEmpty => 'No hay alertas meteorológicas guardadas.';

  @override
  String weatherAlertWindThreshold(Object speed) {
    return 'Alerta de viento a $speed m/s';
  }

  @override
  String get socialFeedEmpty =>
      'Seguí a otros pilotos para ver sus consultas acá.';

  @override
  String get socialCreatePostMediaHint =>
      'Se adjuntará una imagen de tu consulta de vuelo al publicar.';

  @override
  String get socialFeedLoadFailed => 'No se pudo cargar el feed.';

  @override
  String get socialFeedOffline =>
      'Sin conexión — mostrando publicaciones guardadas';

  @override
  String get socialShareFlyCheck => 'Compartir consulta';

  @override
  String get socialCreatePostTitle => 'Compartir consulta';

  @override
  String get socialCaptionLabel => 'Comentario (opcional)';

  @override
  String get socialPublish => 'Publicar';

  @override
  String get socialPostTitle => 'Publicación';

  @override
  String get socialPostLoadFailed => 'No se pudo cargar esta publicación.';

  @override
  String get socialComments => 'Comentarios';

  @override
  String get socialCommentsEmpty => 'Todavía no hay comentarios.';

  @override
  String get socialCommentHint => 'Escribí un comentario…';

  @override
  String get socialFollow => 'Seguir';

  @override
  String get socialFollowRequest => 'Solicitar seguimiento';

  @override
  String get socialPosts => 'Publicaciones';

  @override
  String get socialProfileLoadFailed => 'No se pudo cargar este perfil.';

  @override
  String get socialProfilePostsEmpty => 'Todavía no hay publicaciones.';

  @override
  String get navFeed => 'Inicio';

  @override
  String get navMap => 'Mapa';

  @override
  String get navMessages => 'Mensajes';

  @override
  String get navProfile => 'Perfil';

  @override
  String get exploreResourcesSubtitle => 'Permisos, guías y enlaces oficiales';

  @override
  String get messagesRequiresAuth => 'Iniciá sesión para ver tus mensajes.';

  @override
  String get messagesEmpty => 'Todavía no hay conversaciones';

  @override
  String get messagesEmptySubtitle =>
      'Los mensajes con otros pilotos aparecen acá.';

  @override
  String get messagesLoadFailed => 'No se pudieron cargar tus mensajes.';

  @override
  String get chatLoadFailed => 'No se pudo cargar esta conversación.';

  @override
  String get chatEmpty => 'Todavía no hay mensajes. ¡Saludá!';

  @override
  String get chatInputHint => 'Mensaje…';

  @override
  String get socialMessage => 'Mensaje';

  @override
  String get socialMessageOpenFailed => 'No se pudo iniciar esta conversación.';

  @override
  String get notificationPrefsTitle => 'Notificaciones push';

  @override
  String get notificationPrefsFollows => 'Nuevos seguidores';

  @override
  String get notificationPrefsMessages => 'Mensajes directos';

  @override
  String get notificationPrefsComments => 'Comentarios en tus publicaciones';

  @override
  String get notificationPrefsWeather => 'Alertas meteorológicas';

  @override
  String get notificationPrefsLoadFailed =>
      'No se pudieron cargar las preferencias de notificación.';

  @override
  String get profileSignInPrompt =>
      'Iniciá sesión para ver tu perfil, publicaciones y alertas.';

  @override
  String get socialFlyCheckMissing => 'Faltan datos de la consulta de vuelo.';

  @override
  String get socialReelRetryVideo => 'Reintentar video';

  @override
  String get flightDataSourcesTitle => 'De dónde salen los datos';

  @override
  String get flightDataSourcesHowWeDecideTitle =>
      'Cómo decidimos si podés volar';

  @override
  String get flightDataSourcesHowWeDecideBody =>
      'Cuando tocás el mapa, vemos qué zonas contienen ese punto a la altitud prevista, y si tu permiso y tu modalidad de vuelo están permitidos en cada una. Las reglas de altitud y alcance visual son de la Resolución ANAC 550/2025 y la RAAC 100.';

  @override
  String get flightDataSourcesPermissionsTitle => 'Tu permiso y modalidad';

  @override
  String get flightDataSourcesPermissionsBody =>
      'El permiso lo elegís en la app; no se verifica con ningún registro. Las categorías siguen la Resolución ANAC 550/2025 y la RAAC 100.';

  @override
  String get flightDataSourcesZonesTitle => 'Zonas de restricción';

  @override
  String get flightDataSourcesZoneMadhelTitle => 'ANAC MADHEL';

  @override
  String get flightDataSourcesZoneMadhelBody =>
      'Aeródromos y helipuertos. La zona de un aeródromo se mide desde las cabeceras de sus pistas; si no se conocen, desde la posición publicada.';

  @override
  String get flightDataSourcesZoneOpenAipTitle => 'OpenAIP';

  @override
  String get flightDataSourcesZoneOpenAipBody =>
      'Espacio aéreo mantenido por la comunidad, con su contorno publicado.';

  @override
  String get flightDataSourcesZoneCuratedTitle =>
      'Sitios de gobierno e infraestructura';

  @override
  String get flightDataSourcesZoneCuratedBody =>
      'Contornos y posiciones del IGN y de OpenStreetMap, y algunos medidos en imágenes satelitales. Los sitios con posición y sin contorno se muestran como un círculo.';

  @override
  String get flightDataSourcesZoneFeedBody =>
      'Nuestro servidor une estas fuentes. La app las descarga cuando hay conexión y, si no, usa la última copia guardada.';

  @override
  String get flightDataSourcesWeatherOpenMeteoTitle => 'Open-Meteo';

  @override
  String get flightDataSourcesWeatherOpenMeteoBody =>
      'Viento y ráfagas (modelo DWD ICON).';

  @override
  String get flightDataSourcesWeatherSmnTitle => 'SMN';

  @override
  String get flightDataSourcesWeatherSmnBody =>
      'Alertas meteorológicas oficiales.';

  @override
  String get flightDataSourcesDisclaimer =>
      'Las zonas pueden estar incompletas o desactualizadas. Faltan los corredores de helicópteros de Buenos Aires, el corredor Sarmiento de Córdoba y los edificios públicos que no están en OpenStreetMap. ANAC, los aeródromos, los NOTAM y la AIP son las fuentes válidas.';

  @override
  String get flightDataSourcesSettingsSubtitle =>
      'Zonas, marco de permisos, búsqueda y clima';

  @override
  String get flightDataSourcesMapLink => '¿De dónde salen estos datos?';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicySubtitle => 'Cómo manejamos tus datos';

  @override
  String get goToMap => 'Ir al mapa';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Volver';

  @override
  String get retry => 'Reintentar';

  @override
  String get send => 'Enviar';

  @override
  String get remove => 'Quitar';

  @override
  String listAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String reasonInsideZone(String zone) {
    return 'Está dentro de $zone, que tu permiso no cubre.';
  }

  @override
  String reasonInsideZoneMore(String zone, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas',
      one: '1 zona',
    );
    return 'Está dentro de $zone y $_temp0 más que tu permiso no cubre.';
  }

  @override
  String reasonClosedZone(String category, String zone) {
    return '$category: $zone. Ningún permiso habitual la cubre.';
  }

  @override
  String reasonHeight(int min, int max, String zone) {
    return 'Con $min–$max m entrás en esta zona: $zone.';
  }

  @override
  String get reasonNoZones =>
      'No hay zonas restringidas registradas en este punto.';

  @override
  String reasonClearBelow(int max, String zone) {
    return 'No hay zonas registradas hasta $max m. Más arriba entrás en esta: $zone.';
  }

  @override
  String get reasonCovered => 'Tu permiso cubre todas las zonas de este punto.';

  @override
  String get reasonCoveredAtc =>
      'Tu permiso cubre todas las zonas de este punto. Coordiná con ATC antes de volar.';

  @override
  String reasonDataOld(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Los datos de zonas son del $dateString. Consultá la AIP y los NOTAM antes de volar.';
  }

  @override
  String get reasonDataOldUnknown =>
      'No sabemos de cuándo son los datos de zonas. Consultá la AIP y los NOTAM antes de volar.';

  @override
  String withThisFlight(String place) {
    return '$place, con este vuelo';
  }

  @override
  String heightAdviceAllowed(int max) {
    return 'Hasta $max m podés volar';
  }

  @override
  String heightAdviceCovered(int max) {
    return 'Hasta $max m tu permiso cubre el vuelo';
  }

  @override
  String heightAdviceBody(String zone, int max) {
    return '$zone: empieza a $max m sobre el terreno.';
  }

  @override
  String heightAdviceAction(int min, int max) {
    return 'Cambiar mi vuelo a $min–$max m';
  }

  @override
  String answerChangesAt(int max, String zone) {
    return 'La respuesta cambia a $max m, donde empieza esta zona: $zone.';
  }

  @override
  String get whoCanAuthorise => 'Quién puede autorizarlo';

  @override
  String get authorityAtc => 'el control de tránsito aéreo (ATC)';

  @override
  String get authorityParks => 'la Administración de Parques Nacionales';

  @override
  String get authorityAerodrome => 'el jefe del aeródromo';

  @override
  String get authorityHeliport => 'el titular de cada helipuerto';

  @override
  String get authorityFacility => 'la autoridad de la instalación';

  @override
  String get authorityArea => 'la autoridad a cargo de la zona';

  @override
  String minimumPermit(String label) {
    return 'Requisito mínimo: $label.';
  }

  @override
  String get commercialNotEnough =>
      'Una autorización comercial sola no alcanza.';

  @override
  String zonesHere(int count) {
    return 'Zonas en este punto ($count)';
  }

  @override
  String zoneRadius(String km) {
    return '$km km de radio';
  }

  @override
  String zoneNameCtr(String name) {
    return 'Zona de control $name';
  }

  @override
  String zoneNameTma(String name) {
    return 'Área terminal $name';
  }

  @override
  String zoneNameAtz(String name) {
    return 'Zona de tránsito $name';
  }

  @override
  String zoneNameHeliport(String name) {
    return 'Helipuerto $name';
  }

  @override
  String heliportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count helipuertos',
      one: '1 helipuerto',
    );
    return '$_temp0';
  }

  @override
  String heliportNearest(String km) {
    return 'el más cercano a $km km';
  }

  @override
  String get showOnMap => 'Ver en el mapa';

  @override
  String get backToAnswer => 'Volver a la respuesta';

  @override
  String zoneOfficialName(String name) {
    return 'Nombre oficial: $name';
  }

  @override
  String get coordinates => 'Coordenadas';

  @override
  String zoneDataDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Datos de zonas del $dateString';
  }

  @override
  String get zoneDataDateUnknown => 'Datos de zonas sin fecha conocida';

  @override
  String staleTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Datos del $dateString: desactualizados';
  }

  @override
  String get staleTitleUnknown => 'Datos sin fecha conocida';

  @override
  String get guidanceOnly =>
      'Datos orientativos. Verificá siempre con ANAC antes de volar.';

  @override
  String get beforeTakeOff => 'Antes de despegar';

  @override
  String get mapPromptTitle => '¿Puedo volar acá?';

  @override
  String get mapPromptBody => 'Tocá el mapa o buscá un lugar.';

  @override
  String get checkMyLocation => 'Consultar mi ubicación';

  @override
  String get locating => 'Buscando tu ubicación…';

  @override
  String get flightSetup => 'Tu vuelo';

  @override
  String get seeZonesAndPermits => 'Ver zonas y permisos';

  @override
  String get seeDetails => 'Ver detalles';

  @override
  String get hideDetails => 'Ocultar detalles';

  @override
  String get locationDeniedTitle => 'No podemos ver tu ubicación';

  @override
  String get locationDeniedBody =>
      'Activá el permiso de ubicación en los ajustes del teléfono, o tocá un punto del mapa.';

  @override
  String get openPhoneSettings => 'Abrir ajustes del teléfono';

  @override
  String get mapLegend => 'Referencias del mapa';

  @override
  String get legendRestricted => 'Zona restringida, aeródromo o helipuerto';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get basemapUnavailableTitle => 'El fondo del mapa no carga.';

  @override
  String get basemapUnavailableBody =>
      'Las zonas y las respuestas siguen funcionando con los datos guardados.';

  @override
  String windLegendMax(int max) {
    return '$max m/s o más';
  }

  @override
  String altitudeAboveGround(int min, int max) {
    return '$min–$max m sobre el terreno';
  }

  @override
  String get lowestAltitude => 'Altitud mínima';

  @override
  String get highestAltitude => 'Altitud máxima';

  @override
  String lockedRequires(String category) {
    return 'Requiere: $category';
  }

  @override
  String get searching => 'Buscando…';

  @override
  String get searchFailedTitle => 'No se pudo buscar';

  @override
  String get searchFailedBody =>
      'Revisá tu conexión. El mapa sigue funcionando: podés tocar un punto.';

  @override
  String get searchNoResultsBody =>
      'Revisá cómo está escrito, o tocá el punto en el mapa.';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsSectionData => 'Datos y normas';

  @override
  String get settingsSectionAbout => 'Acerca de';

  @override
  String dataFreshness(DateTime date, int days) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zonas actualizadas el $dateString. Pasados $days días sin actualizar, la app responde «No estamos seguros».';
  }

  @override
  String dataFreshnessOld(DateTime date, int days) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zonas actualizadas el $dateString, hace más de $days días. Hasta que se actualicen, la app responde «No estamos seguros» donde no encuentra restricciones.';
  }

  @override
  String get dataFreshnessUnknown =>
      'No sabemos cuándo se actualizaron las zonas. La app responde «No estamos seguros» donde no encuentra restricciones.';

  @override
  String get otherPermits => 'Otros permisos';

  @override
  String get allPermits => 'Permisos';

  @override
  String get flightDataSourcesZoneAipTitle => 'ANAC AIP';

  @override
  String get flightDataSourcesZoneAipBody =>
      'Zonas de control, prohibidas y restringidas, con su contorno publicado. Algunos tramos por calles, vías y costa están simplificados. Las superficies de aproximación las calcula el proyecto con las pistas y el terreno.';

  @override
  String get flightDataSourcesZoneParksTitle => 'Parques nacionales';

  @override
  String get flightDataSourcesZoneParksBody =>
      'Límites del Instituto Geográfico Nacional (IGN).';

  @override
  String get flightDataSourcesOtherTitle => 'Clima y búsqueda';

  @override
  String get flightDataSourcesOsmTitle => 'OpenStreetMap';

  @override
  String get flightDataSourcesOsmBody =>
      'Sitios, líneas eléctricas, pistas y límites de las zonas, y búsqueda de ciudades y direcciones. Datos © colaboradores de OpenStreetMap, con licencia ODbL.';

  @override
  String get appName => 'Dónde Volar';

  @override
  String get authSignUpFailed =>
      'No se pudo crear la cuenta. Revisá tus datos y la conexión.';

  @override
  String get weatherAlertSaveFailed => 'No se pudo guardar la alerta.';

  @override
  String get weatherAlertsFailed =>
      'No se pudieron actualizar tus alertas meteorológicas.';

  @override
  String get findPilots => 'Buscar pilotos';

  @override
  String get openProfile => 'Ver perfil';

  @override
  String get exploreEmptyBody =>
      'Escribí el usuario exacto para abrir el perfil.';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentarios',
      one: '1 comentario',
      zero: 'Sin comentarios',
    );
    return '$_temp0';
  }

  @override
  String get socialFeedEmptyTitle => 'Todavía no hay publicaciones';

  @override
  String get socialCreatePostFailed => 'No se pudo publicar. Intentá de nuevo.';

  @override
  String get socialFollowFailed =>
      'No se pudo enviar la solicitud. Intentá de nuevo.';

  @override
  String get socialCommentFailed =>
      'No se pudo enviar el comentario. Intentá de nuevo.';

  @override
  String get chatSendFailed =>
      'No se pudo enviar el mensaje. Intentá de nuevo.';

  @override
  String get photoUnavailable => 'Foto no disponible';

  @override
  String get videoUnavailable => 'Video no disponible';

  @override
  String get selectedPoint => 'Punto elegido';

  @override
  String reasonNoZonesAtHeight(int min, int max) {
    return 'No hay zonas restringidas registradas en este punto entre $min y $max m.';
  }

  @override
  String get authorityAnac => 'ANAC';

  @override
  String get zoneNameUnnamed => 'Zona sin nombre';

  @override
  String get reasonUnknownHeight =>
      'Algunas zonas empiezan a una altura sobre el nivel del mar que no se puede comparar con exactitud con la tuya.';

  @override
  String altitudeBand(int min, int max) {
    return '$min–$max m';
  }

  @override
  String get weatherUnavailable => 'Clima no disponible';

  @override
  String weatherWindOnly(String speed) {
    return 'Viento $speed m/s';
  }

  @override
  String get generalRules =>
      'Reglas generales: volá de día, con el dron a la vista, a menos de 122 m y lejos de las personas.';

  @override
  String get licenseMapData => 'Datos del mapa';

  @override
  String get licenseZones => 'Zonas de restricción de vuelo';

  @override
  String get licensePlaceSearch => 'Búsqueda de lugares';

  @override
  String get licenseWeatherOverlay => 'Capa de viento';

  @override
  String get licenseWeatherAlerts => 'Alertas meteorológicas';
}
