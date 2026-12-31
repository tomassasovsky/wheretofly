// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Where to Fly · Argentina';

  @override
  String get yourPermission => 'Your permission';

  @override
  String get permissionsAndResources => 'Permits and resources';

  @override
  String get verdictAllowed => 'You can fly here';

  @override
  String get verdictAllowedWithPermission => 'You can fly with your permit';

  @override
  String get verdictNotAllowed => 'You can\'t fly here';

  @override
  String get verdictUncertain => 'Not sure';

  @override
  String get uncertainReasonsHeading => 'Why we\'re not sure';

  @override
  String get reasonZoneDataUnavailable =>
      'Zone data is unavailable — we can\'t confirm this point is clear.';

  @override
  String get checkingNotams => 'Checking temporary notices…';

  @override
  String get checkingNotamsBody => 'NOTAMs published by ANAC';

  @override
  String get weatherLoadingBody => 'Wind and storm alerts';

  @override
  String get weatherReasonWindUnknown => 'No wind data for this place';

  @override
  String get weatherReasonAlertsNotChecked =>
      'Favorable wind. Storm alerts not checked.';

  @override
  String get reasonNotamsNotChecked =>
      'We couldn\'t read the temporary notices (NOTAMs). Check them with ANAC before flying.';

  @override
  String get reasonZoneDataOutdated =>
      'The zone data is out of date, so we can\'t confirm this answer. Check the AIP and NOTAMs before flying.';

  @override
  String get socialVerdictUnavailable => 'Verdict unavailable';

  @override
  String get coversZone => 'Your permit covers this zone';

  @override
  String get notCoversZone => 'Your permit does not cover this zone';

  @override
  String get howToRequest => 'How to request a permit';

  @override
  String get recommendedPermitGuide => 'Recommended for this location';

  @override
  String get resourcesTitle => 'Permits and resources';

  @override
  String get resourcesIntro =>
      'How to request each permit in Argentina. ANAC is the authoritative source.';

  @override
  String get locateMe => 'Use my location';

  @override
  String couldNotOpen(Object url) {
    return 'Could not open $url';
  }

  @override
  String get locationServiceDisabled =>
      'Location services are off. Enable them and try again.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get locationPermissionDeniedForever =>
      'Location permission permanently denied. Enable it in system settings.';

  @override
  String get locationUnavailable => 'Could not get your location.';

  @override
  String get outsideArgentina =>
      'This location may be outside Argentina. Zone data may be incomplete or unavailable.';

  @override
  String get searchHint => 'City or address';

  @override
  String get searchNoResults => 'No results found.';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get settings => 'Settings';

  @override
  String get attributions => 'Licenses & attributions';

  @override
  String get attributionsSubtitle =>
      'Map data, weather sources, and open-source packages';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get cancel => 'Cancel';

  @override
  String get flightModality => 'Flight modality';

  @override
  String modalityRequires(Object modality, Object category) {
    return '$modality requires $category.';
  }

  @override
  String get done => 'Done';

  @override
  String get sponsorMe => 'Sponsor me';

  @override
  String get sponsorMeDescription => 'Support development on Cafecito.';

  @override
  String get creditsDevelopedBy => 'Developed by Tomás Sasovsky';

  @override
  String get creditsWebsite => 'Website';

  @override
  String get creditsGithub => 'GitHub';

  @override
  String get permRecreational => 'Recreational / no license';

  @override
  String get permRegistered => 'Registered ANAC pilot';

  @override
  String get permCommercial => 'Authorized / commercial';

  @override
  String get permSpecial => 'Special per-zone permit';

  @override
  String get permRecreationalShort => 'Recreational';

  @override
  String get permRegisteredShort => 'Registered';

  @override
  String get permCommercialShort => 'Commercial';

  @override
  String get permSpecialShort => 'Permit';

  @override
  String get anacAbierta => 'Open Category';

  @override
  String get anacAbiertaReg => 'Open Category (registered)';

  @override
  String get anacEspecifica => 'Specific Category';

  @override
  String get anacCaseByCase => 'Case-by-case authorization';

  @override
  String get modVlos => 'Visual line of sight (VLOS)';

  @override
  String get modVlosDesc =>
      'Within the pilot\'s visual line of sight, daytime. The baseline Open Category operation.';

  @override
  String get modEvlos => 'Extended visual (EVLOS)';

  @override
  String get modEvlosDesc =>
      'Visual range assisted by observers. Requires a registered operator.';

  @override
  String get modBvlos => 'BVLOS / FPV';

  @override
  String get modBvlosDesc =>
      'Beyond visual line of sight (including immersive FPV without an observer). Requires operational authorization (Specific Category).';

  @override
  String get modNight => 'Night flight';

  @override
  String get modNightDesc =>
      'Operation at night. Requires operational authorization (Specific Category).';

  @override
  String get modOverPeople => 'Over people';

  @override
  String get modOverPeopleDesc =>
      'Flight over people or crowds. Requires operational authorization (Specific Category).';

  @override
  String get zcControlled => 'Controlled airspace';

  @override
  String get zcProhibited => 'Prohibited area';

  @override
  String get zcRestricted => 'Restricted area';

  @override
  String get zcPark => 'Protected natural area';

  @override
  String get zcInfra => 'Critical infrastructure';

  @override
  String get zcOpen => 'Open area';

  @override
  String get resRecSummary =>
      'Recreational flight in the Open Category needs no license. Drones under 250 g are essentially deregulated. Keep VLOS, daytime, max 122 m and away from people.';

  @override
  String get resRegSummary =>
      'Register as an operator with ANAC. Registration enables full Open Category operation and is the first step to request Specific Category authorizations.';

  @override
  String get resComSummary =>
      'For commercial or higher-risk operations (Specific Category) you need an ANAC operational authorization: risk assessment (SORA) and an operations manual.';

  @override
  String get resSpecSummary =>
      'To fly in controlled airspace, near an aerodrome or heliport, or in a restricted area you need a case-by-case permit, even if you hold a commercial authorisation.';

  @override
  String get r1Title => 'Drone regulations (ANAC)';

  @override
  String get r1Desc => 'Official summary of Resolution 550/2025 and RAAC 100.';

  @override
  String get r2Title => 'Basic operating rules';

  @override
  String get r2Desc =>
      'VLOS, daytime, up to 122 m above ground, without flying over people or crowds.';

  @override
  String get r3Title => 'RPA / RPAS — ANAC procedures';

  @override
  String get r3Desc =>
      'Official remotely-piloted aircraft page: registration and requirements.';

  @override
  String get r4Title => 'Trámites a Distancia (TAD)';

  @override
  String get r4Desc =>
      'The State\'s platform to start registration and authorization procedures online.';

  @override
  String get r5Title => 'Operational authorization (Specific Category)';

  @override
  String get r5Desc =>
      'Requirements for night, urban or BVLOS flight. Handled by ANAC.';

  @override
  String get r6Title => 'Contact ANAC';

  @override
  String get r6Desc =>
      'Questions about certifications and operational authorizations.';

  @override
  String get r7Title => 'Controlled airspace (ATC)';

  @override
  String get r7Desc =>
      'Coordination with the air traffic control unit of the airport.';

  @override
  String get r8Title => 'Protected natural areas (APN)';

  @override
  String get r8Desc =>
      'Permit from the National Parks Administration to fly in national parks.';

  @override
  String get r9Title => 'NOTAM / AIP';

  @override
  String get r9Desc =>
      'Check notices to airmen and the aeronautical information publication before each flight.';

  @override
  String get plannedAltitude => 'Planned altitude';

  @override
  String get plannedAltitudeHintOpen =>
      'The Open Category goes up to 122 m. Zones you cross on the way up count too.';

  @override
  String get plannedAltitudeHintExtended =>
      'Above 122 m you need a Specific Category authorisation from ANAC, or a written permit that states your maximum altitude.';

  @override
  String altitudeMeters(String meters) {
    return '$meters m AGL';
  }

  @override
  String get zoneVerticalUnknown => 'Treated as active at every altitude.';

  @override
  String zoneVerticalRangeAgl(Object lower, Object upper) {
    return '$lower–$upper m above ground';
  }

  @override
  String zoneVerticalFloorAgl(Object lower) {
    return 'From $lower m above ground';
  }

  @override
  String zoneVerticalCeilingAgl(Object upper) {
    return 'Up to $upper m above ground';
  }

  @override
  String zoneVerticalFloorMsl(Object lower) {
    return 'From about $lower m above sea level';
  }

  @override
  String zoneVerticalCeilingMsl(Object upper) {
    return 'Up to about $upper m above sea level';
  }

  @override
  String get zonesSkippedByAltitude => 'Zones outside your altitude';

  @override
  String get mslGroundElevationDisclaimer =>
      'Heights above sea level are compared as if the ground were at sea level. In the mountains the result may be wrong; check the AIP.';

  @override
  String get flightNotPossibleHere =>
      'No standard authorisation allows flying here.';

  @override
  String get controlledAirspaceCoordination =>
      'Coordinate with ATC before flying. Your authorisation doesn\'t replace clearance from the tower.';

  @override
  String get permCommercialConfigHint =>
      'Specific Category. Doesn\'t replace ATC or site permission.';

  @override
  String get permSpecialConfigHint =>
      'You already have approval for this place.';

  @override
  String get authLoginTitle => 'Log in';

  @override
  String get authSignUpTitle => 'Create account';

  @override
  String get authSignUpPrompt => 'Need an account? Sign up';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authHandle => 'Handle';

  @override
  String get authDisplayName => 'Display name';

  @override
  String get authAccount => 'Account';

  @override
  String get authLogOut => 'Log out';

  @override
  String get authLogIn => 'Log in';

  @override
  String get authLoginFailed =>
      'Could not log in. Check your credentials and connection.';

  @override
  String get authContinueWithoutAccount => 'Continue without account';

  @override
  String get splashLoading => 'Loading zones…';

  @override
  String weatherWind(Object speed, Object gust) {
    return 'Wind $speed m/s · gusts $gust m/s';
  }

  @override
  String get weatherDisclaimer =>
      'Guidance only. The pilot is responsible under RAAC 100.';

  @override
  String get weatherReasonSmnAlert => 'Active weather alert (SMN)';

  @override
  String get weatherReasonWindHigh => 'Wind too strong for safe flight';

  @override
  String get weatherReasonWindElevated => 'Strong wind for light drones';

  @override
  String get weatherReasonWindModerate => 'Take care: moderate wind';

  @override
  String get weatherReasonFavorable => 'Favorable conditions';

  @override
  String get mapWindOverlayToggle => 'Show wind gusts';

  @override
  String get mapWindLegendTitle => 'Wind gusts (10 m)';

  @override
  String get weatherLoading => 'Loading weather…';

  @override
  String get weatherFetchFailed => 'The zone answer still applies.';

  @override
  String get weatherNetworkTimeout =>
      'Weather timed out. Try again in a moment.';

  @override
  String get weatherRateLimited =>
      'Weather service is busy. Wait a minute and try again.';

  @override
  String get weatherUpstreamUnavailable =>
      'The weather service is down. The zone answer still applies.';

  @override
  String zoneFeedStale(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zone data is from $dateString. Until it is updated, the app can\'t say a place is clear.';
  }

  @override
  String get zoneFeedStaleUnknownDate =>
      'The age of the zone data is unknown. Until it is updated, the app can\'t say a place is clear.';

  @override
  String get weatherAlertsTitle => 'Weather alerts';

  @override
  String get weatherAlertSave => 'Alert me here';

  @override
  String get weatherAlertSaved => 'Weather alert saved.';

  @override
  String get weatherAlertLabel => 'Location name';

  @override
  String get weatherAlertEmpty => 'No saved weather alerts.';

  @override
  String weatherAlertWindThreshold(Object speed) {
    return 'Wind alert at $speed m/s';
  }

  @override
  String get socialFeedEmpty => 'Follow pilots to see their checks here.';

  @override
  String get socialCreatePostMediaHint =>
      'A snapshot from your fly check will be attached when you publish.';

  @override
  String get socialFeedLoadFailed => 'Could not load the feed.';

  @override
  String get socialFeedOffline => 'Offline — showing saved posts';

  @override
  String get socialShareFlyCheck => 'Share fly check';

  @override
  String get socialCreatePostTitle => 'Share fly check';

  @override
  String get socialCaptionLabel => 'Comment (optional)';

  @override
  String get socialPublish => 'Publish';

  @override
  String get socialPostTitle => 'Post';

  @override
  String get socialPostLoadFailed => 'Could not load this post.';

  @override
  String get socialComments => 'Comments';

  @override
  String get socialCommentsEmpty => 'No comments yet.';

  @override
  String get socialCommentHint => 'Write a comment…';

  @override
  String get socialFollow => 'Follow';

  @override
  String get socialFollowRequest => 'Request follow';

  @override
  String get socialPosts => 'Posts';

  @override
  String get socialProfileLoadFailed => 'Could not load this profile.';

  @override
  String get socialProfilePostsEmpty => 'No posts yet.';

  @override
  String get navFeed => 'Feed';

  @override
  String get navMap => 'Map';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get exploreResourcesSubtitle => 'Permits, guides, and official links';

  @override
  String get messagesRequiresAuth => 'Sign in to view your messages.';

  @override
  String get messagesEmpty => 'No conversations yet';

  @override
  String get messagesEmptySubtitle =>
      'Your messages with other pilots will appear here.';

  @override
  String get messagesLoadFailed => 'Could not load your messages.';

  @override
  String get chatLoadFailed => 'Could not load this conversation.';

  @override
  String get chatEmpty => 'No messages yet. Say hello!';

  @override
  String get chatInputHint => 'Message…';

  @override
  String get socialMessage => 'Message';

  @override
  String get socialMessageOpenFailed => 'Could not start this conversation.';

  @override
  String get notificationPrefsTitle => 'Push notifications';

  @override
  String get notificationPrefsFollows => 'New followers';

  @override
  String get notificationPrefsMessages => 'Direct messages';

  @override
  String get notificationPrefsComments => 'Comments on your posts';

  @override
  String get notificationPrefsWeather => 'Weather alerts';

  @override
  String get notificationPrefsLoadFailed =>
      'Could not load notification settings.';

  @override
  String get profileSignInPrompt =>
      'Sign in to see your profile, posts, and saved alerts.';

  @override
  String get socialFlyCheckMissing => 'Missing fly-check data.';

  @override
  String get socialReelRetryVideo => 'Retry video';

  @override
  String get flightDataSourcesTitle => 'Where our data comes from';

  @override
  String get flightDataSourcesHowWeDecideTitle =>
      'How we decide if you can fly';

  @override
  String get flightDataSourcesHowWeDecideBody =>
      'When you tap the map, we check which zones contain that point at your planned altitude, and whether your permit and type of flight are allowed in each one. The altitude and line-of-sight rules come from ANAC Resolution 550/2025 and RAAC 100.';

  @override
  String get flightDataSourcesPermissionsTitle =>
      'Your permission and modality';

  @override
  String get flightDataSourcesPermissionsBody =>
      'You choose your permit in the app; it is not checked against any registry. The categories follow ANAC Resolution 550/2025 and RAAC 100.';

  @override
  String get flightDataSourcesZonesTitle => 'Restriction zones';

  @override
  String get flightDataSourcesZoneMadhelTitle => 'ANAC MADHEL';

  @override
  String get flightDataSourcesZoneMadhelBody =>
      'Aerodromes and heliports. An aerodrome\'s zone is measured from its runway thresholds, or from the published position when they are not known.';

  @override
  String get flightDataSourcesZoneOpenAipTitle => 'OpenAIP';

  @override
  String get flightDataSourcesZoneOpenAipBody =>
      'Airspace maintained by the community, with its published outline.';

  @override
  String get flightDataSourcesZoneCuratedTitle =>
      'Government sites and infrastructure';

  @override
  String get flightDataSourcesZoneCuratedBody =>
      'Outlines and positions from IGN and OpenStreetMap, and some measured on satellite images. Sites with a position and no outline are shown as a circle.';

  @override
  String get flightDataSourcesZoneFeedBody =>
      'Our server joins these sources. The app downloads them when it is online, and otherwise uses the last saved copy.';

  @override
  String get flightDataSourcesWeatherOpenMeteoTitle => 'Open-Meteo';

  @override
  String get flightDataSourcesWeatherOpenMeteoBody =>
      'Wind and gusts (DWD ICON model).';

  @override
  String get flightDataSourcesWeatherSmnTitle => 'SMN';

  @override
  String get flightDataSourcesWeatherSmnBody => 'Official weather alerts.';

  @override
  String get flightDataSourcesDisclaimer =>
      'Zones may be incomplete or out of date. The Buenos Aires helicopter corridors, the Sarmiento corridor in Córdoba and public buildings that are not in OpenStreetMap are missing. ANAC, the aerodromes, the NOTAMs and the AIP are the authoritative sources.';

  @override
  String get flightDataSourcesSettingsSubtitle =>
      'Zones, permissions framework, search, and weather';

  @override
  String get flightDataSourcesMapLink => 'Where does this data come from?';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'How we handle your data';

  @override
  String get goToMap => 'Go to the map';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Try again';

  @override
  String get send => 'Send';

  @override
  String get remove => 'Remove';

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String reasonInsideZone(String zone) {
    return 'It is inside $zone, which your permit doesn\'t cover.';
  }

  @override
  String reasonInsideZoneMore(String zone, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more zones',
      one: '1 more zone',
    );
    return 'It is inside $zone and $_temp0 your permit doesn\'t cover.';
  }

  @override
  String reasonClosedZone(String category, String zone) {
    return '$category: $zone. No standard permit covers it.';
  }

  @override
  String reasonHeight(int min, int max, String zone) {
    return 'At $min–$max m you enter this zone: $zone.';
  }

  @override
  String get reasonNoZones => 'No restricted zones registered at this point.';

  @override
  String reasonClearBelow(int max, String zone) {
    return 'No zones registered up to $max m. Above that you enter this one: $zone.';
  }

  @override
  String get reasonCovered => 'Your permit covers every zone at this point.';

  @override
  String get reasonCoveredAtc =>
      'Your permit covers every zone at this point. Coordinate with ATC before flying.';

  @override
  String reasonDataOld(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'The zone data is from $dateString. Check the AIP and NOTAMs before flying.';
  }

  @override
  String get reasonDataOldUnknown =>
      'We don\'t know how old the zone data is. Check the AIP and NOTAMs before flying.';

  @override
  String withThisFlight(String place) {
    return '$place, with this flight';
  }

  @override
  String heightAdviceAllowed(int max) {
    return 'Up to $max m you can fly';
  }

  @override
  String heightAdviceCovered(int max) {
    return 'Up to $max m your permit covers the flight';
  }

  @override
  String heightAdviceBody(String zone, int max) {
    return '$zone starts at $max m above ground.';
  }

  @override
  String heightAdviceAction(int min, int max) {
    return 'Change my flight to $min–$max m';
  }

  @override
  String answerChangesAt(int max, String zone) {
    return 'The answer changes at $max m, where this zone starts: $zone.';
  }

  @override
  String get whoCanAuthorise => 'Who can authorise it';

  @override
  String get authorityAtc => 'air traffic control (ATC)';

  @override
  String get authorityParks => 'the National Parks Administration';

  @override
  String get authorityAerodrome => 'the head of the aerodrome';

  @override
  String get authorityHeliport => 'the owner of each heliport';

  @override
  String get authorityFacility => 'the operator of the facility';

  @override
  String get authorityArea => 'the authority in charge of the area';

  @override
  String minimumPermit(String label) {
    return 'Minimum required: $label.';
  }

  @override
  String get commercialNotEnough =>
      'A commercial authorisation alone isn\'t enough.';

  @override
  String zonesHere(int count) {
    return 'Zones at this point ($count)';
  }

  @override
  String zoneRadius(String km) {
    return '$km km radius';
  }

  @override
  String zoneNameCtr(String name) {
    return '$name control zone';
  }

  @override
  String zoneNameTma(String name) {
    return '$name terminal area';
  }

  @override
  String zoneNameAtz(String name) {
    return '$name aerodrome traffic zone';
  }

  @override
  String zoneNameHeliport(String name) {
    return '$name heliport';
  }

  @override
  String heliportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heliports',
      one: '1 heliport',
    );
    return '$_temp0';
  }

  @override
  String heliportNearest(String km) {
    return 'the nearest at $km km';
  }

  @override
  String get showOnMap => 'Show on the map';

  @override
  String get backToAnswer => 'Back to the answer';

  @override
  String zoneOfficialName(String name) {
    return 'Official name: $name';
  }

  @override
  String get coordinates => 'Coordinates';

  @override
  String zoneDataDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zone data from $dateString';
  }

  @override
  String get zoneDataDateUnknown => 'Zone data of unknown date';

  @override
  String staleTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Data from $dateString: out of date';
  }

  @override
  String get staleTitleUnknown => 'Data of unknown date';

  @override
  String get guidanceOnly =>
      'Guidance only. Always check with ANAC before flying.';

  @override
  String get beforeTakeOff => 'Before take-off';

  @override
  String get mapPromptTitle => 'Can I fly here?';

  @override
  String get mapPromptBody => 'Tap the map or search for a place.';

  @override
  String get checkMyLocation => 'Check my location';

  @override
  String get locating => 'Finding your location…';

  @override
  String get flightSetup => 'Your flight';

  @override
  String get seeZonesAndPermits => 'See zones and permits';

  @override
  String get seeDetails => 'See details';

  @override
  String get hideDetails => 'Hide details';

  @override
  String get locationDeniedTitle => 'We can\'t see your location';

  @override
  String get locationDeniedBody =>
      'Allow location in the phone settings, or tap a point on the map.';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String get mapLegend => 'Map key';

  @override
  String get legendRestricted => 'Restricted area, aerodrome or heliport';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get basemapUnavailableTitle => 'The map background isn\'t loading.';

  @override
  String get basemapUnavailableBody =>
      'Zones and answers still work with the saved data.';

  @override
  String windLegendMax(int max) {
    return '$max m/s or more';
  }

  @override
  String altitudeAboveGround(int min, int max) {
    return '$min–$max m above ground';
  }

  @override
  String get lowestAltitude => 'Lowest altitude';

  @override
  String get highestAltitude => 'Highest altitude';

  @override
  String lockedRequires(String category) {
    return 'Requires: $category';
  }

  @override
  String get searching => 'Searching…';

  @override
  String get searchFailedTitle => 'Couldn\'t search';

  @override
  String get searchFailedBody =>
      'Check your connection. The map still works: you can tap a point.';

  @override
  String get searchNoResultsBody =>
      'Check the spelling, or tap the point on the map.';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsSectionData => 'Data and rules';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String dataFreshness(DateTime date, int days) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zones updated on $dateString. After $days days without an update, the app answers “Not sure”.';
  }

  @override
  String dataFreshnessOld(DateTime date, int days) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zones updated on $dateString, more than $days days ago. Until they are updated, the app answers “Not sure” where it finds no restriction.';
  }

  @override
  String get dataFreshnessUnknown =>
      'We don\'t know when the zones were last updated. The app answers “Not sure” where it finds no restriction.';

  @override
  String get otherPermits => 'Other permits';

  @override
  String get allPermits => 'Permits';

  @override
  String get flightDataSourcesZoneAipTitle => 'ANAC AIP';

  @override
  String get flightDataSourcesZoneAipBody =>
      'Control zones, prohibited areas and restricted areas, with their published outline. Some stretches along streets, railways and the coast are simplified. The project calculates the approach surfaces from the runways and the terrain.';

  @override
  String get flightDataSourcesZoneParksTitle => 'National parks';

  @override
  String get flightDataSourcesZoneParksBody =>
      'Boundaries from the Instituto Geográfico Nacional (IGN).';

  @override
  String get flightDataSourcesOtherTitle => 'Weather and search';

  @override
  String get flightDataSourcesOsmTitle => 'OpenStreetMap';

  @override
  String get flightDataSourcesOsmBody =>
      'Sites, power lines, runways and borders used in the zones, and city and address search. Data © OpenStreetMap contributors, under the ODbL licence.';

  @override
  String get appName => 'Where to Fly';

  @override
  String get authSignUpFailed =>
      'Could not create the account. Check your details and connection.';

  @override
  String get weatherAlertSaveFailed => 'Could not save the alert.';

  @override
  String get weatherAlertsFailed => 'Could not update your weather alerts.';

  @override
  String get findPilots => 'Find pilots';

  @override
  String get openProfile => 'Open profile';

  @override
  String get exploreEmptyBody => 'Type the exact username to open the profile.';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments',
    );
    return '$_temp0';
  }

  @override
  String get socialFeedEmptyTitle => 'No posts yet';

  @override
  String get socialCreatePostFailed => 'Could not publish. Try again.';

  @override
  String get socialFollowFailed => 'Could not send the request. Try again.';

  @override
  String get socialCommentFailed => 'Could not send the comment. Try again.';

  @override
  String get chatSendFailed => 'Could not send the message. Try again.';

  @override
  String get photoUnavailable => 'Photo not available';

  @override
  String get videoUnavailable => 'Video not available';

  @override
  String get selectedPoint => 'Selected point';

  @override
  String reasonNoZonesAtHeight(int min, int max) {
    return 'No restricted zones registered at this point between $min and $max m.';
  }

  @override
  String get authorityAnac => 'ANAC';

  @override
  String get zoneNameUnnamed => 'Unnamed zone';

  @override
  String get reasonUnknownHeight =>
      'Some zones start at a height above sea level that cannot be compared with yours exactly.';

  @override
  String altitudeBand(int min, int max) {
    return '$min–$max m';
  }

  @override
  String get weatherUnavailable => 'Weather not available';

  @override
  String weatherWindOnly(String speed) {
    return 'Wind $speed m/s';
  }

  @override
  String get generalRules =>
      'General rules: fly in daylight, keep the drone in sight, stay below 122 m and away from people.';

  @override
  String get licenseMapData => 'Map data';

  @override
  String get licenseZones => 'Flight restriction zones';

  @override
  String get licensePlaceSearch => 'Place search';

  @override
  String get licenseWeatherOverlay => 'Weather overlay';

  @override
  String get licenseWeatherAlerts => 'Weather alerts';
}
