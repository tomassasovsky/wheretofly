import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to Fly · Argentina'**
  String get appTitle;

  /// No description provided for @yourPermission.
  ///
  /// In en, this message translates to:
  /// **'Your permission'**
  String get yourPermission;

  /// No description provided for @permissionsAndResources.
  ///
  /// In en, this message translates to:
  /// **'Permits and resources'**
  String get permissionsAndResources;

  /// No description provided for @verdictAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can fly here'**
  String get verdictAllowed;

  /// No description provided for @verdictAllowedWithPermission.
  ///
  /// In en, this message translates to:
  /// **'You can fly with your permit'**
  String get verdictAllowedWithPermission;

  /// No description provided for @verdictNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t fly here'**
  String get verdictNotAllowed;

  /// No description provided for @verdictUncertain.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get verdictUncertain;

  /// No description provided for @uncertainReasonsHeading.
  ///
  /// In en, this message translates to:
  /// **'Why we\'re not sure'**
  String get uncertainReasonsHeading;

  /// No description provided for @reasonZoneDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Zone data is unavailable — we can\'t confirm this point is clear.'**
  String get reasonZoneDataUnavailable;

  /// No description provided for @checkingNotams.
  ///
  /// In en, this message translates to:
  /// **'Checking temporary notices…'**
  String get checkingNotams;

  /// No description provided for @checkingNotamsBody.
  ///
  /// In en, this message translates to:
  /// **'NOTAMs published by ANAC'**
  String get checkingNotamsBody;

  /// No description provided for @weatherLoadingBody.
  ///
  /// In en, this message translates to:
  /// **'Wind and storm alerts'**
  String get weatherLoadingBody;

  /// No description provided for @weatherReasonWindUnknown.
  ///
  /// In en, this message translates to:
  /// **'No wind data for this place'**
  String get weatherReasonWindUnknown;

  /// No description provided for @weatherReasonAlertsNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Favorable wind. Storm alerts not checked.'**
  String get weatherReasonAlertsNotChecked;

  /// No description provided for @reasonNotamsNotChecked.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read the temporary notices (NOTAMs). Check them with ANAC before flying.'**
  String get reasonNotamsNotChecked;

  /// No description provided for @reasonZoneDataOutdated.
  ///
  /// In en, this message translates to:
  /// **'The zone data is out of date, so we can\'t confirm this answer. Check the AIP and NOTAMs before flying.'**
  String get reasonZoneDataOutdated;

  /// No description provided for @socialVerdictUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verdict unavailable'**
  String get socialVerdictUnavailable;

  /// No description provided for @coversZone.
  ///
  /// In en, this message translates to:
  /// **'Your permit covers this zone'**
  String get coversZone;

  /// No description provided for @notCoversZone.
  ///
  /// In en, this message translates to:
  /// **'Your permit does not cover this zone'**
  String get notCoversZone;

  /// No description provided for @howToRequest.
  ///
  /// In en, this message translates to:
  /// **'How to request a permit'**
  String get howToRequest;

  /// No description provided for @recommendedPermitGuide.
  ///
  /// In en, this message translates to:
  /// **'Recommended for this location'**
  String get recommendedPermitGuide;

  /// No description provided for @resourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Permits and resources'**
  String get resourcesTitle;

  /// No description provided for @resourcesIntro.
  ///
  /// In en, this message translates to:
  /// **'How to request each permit in Argentina. ANAC is the authoritative source.'**
  String get resourcesIntro;

  /// No description provided for @locateMe.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get locateMe;

  /// No description provided for @couldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpen(Object url);

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Enable them and try again.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied. Enable it in system settings.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location.'**
  String get locationUnavailable;

  /// No description provided for @outsideArgentina.
  ///
  /// In en, this message translates to:
  /// **'This location may be outside Argentina. Zone data may be incomplete or unavailable.'**
  String get outsideArgentina;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'City or address'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get searchNoResults;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @attributions.
  ///
  /// In en, this message translates to:
  /// **'Licenses & attributions'**
  String get attributions;

  /// No description provided for @attributionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Map data, weather sources, and open-source packages'**
  String get attributionsSubtitle;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @flightModality.
  ///
  /// In en, this message translates to:
  /// **'Flight modality'**
  String get flightModality;

  /// No description provided for @modalityRequires.
  ///
  /// In en, this message translates to:
  /// **'{modality} requires {category}.'**
  String modalityRequires(Object modality, Object category);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @sponsorMe.
  ///
  /// In en, this message translates to:
  /// **'Sponsor me'**
  String get sponsorMe;

  /// No description provided for @sponsorMeDescription.
  ///
  /// In en, this message translates to:
  /// **'Support development on Cafecito.'**
  String get sponsorMeDescription;

  /// No description provided for @creditsDevelopedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed by Tomás Sasovsky'**
  String get creditsDevelopedBy;

  /// No description provided for @creditsWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get creditsWebsite;

  /// No description provided for @creditsGithub.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get creditsGithub;

  /// No description provided for @permRecreational.
  ///
  /// In en, this message translates to:
  /// **'Recreational / no license'**
  String get permRecreational;

  /// No description provided for @permRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered ANAC pilot'**
  String get permRegistered;

  /// No description provided for @permCommercial.
  ///
  /// In en, this message translates to:
  /// **'Authorized / commercial'**
  String get permCommercial;

  /// No description provided for @permSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special per-zone permit'**
  String get permSpecial;

  /// No description provided for @permRecreationalShort.
  ///
  /// In en, this message translates to:
  /// **'Recreational'**
  String get permRecreationalShort;

  /// No description provided for @permRegisteredShort.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get permRegisteredShort;

  /// No description provided for @permCommercialShort.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get permCommercialShort;

  /// No description provided for @permSpecialShort.
  ///
  /// In en, this message translates to:
  /// **'Permit'**
  String get permSpecialShort;

  /// No description provided for @anacAbierta.
  ///
  /// In en, this message translates to:
  /// **'Open Category'**
  String get anacAbierta;

  /// No description provided for @anacAbiertaReg.
  ///
  /// In en, this message translates to:
  /// **'Open Category (registered)'**
  String get anacAbiertaReg;

  /// No description provided for @anacEspecifica.
  ///
  /// In en, this message translates to:
  /// **'Specific Category'**
  String get anacEspecifica;

  /// No description provided for @anacCaseByCase.
  ///
  /// In en, this message translates to:
  /// **'Case-by-case authorization'**
  String get anacCaseByCase;

  /// No description provided for @modVlos.
  ///
  /// In en, this message translates to:
  /// **'Visual line of sight (VLOS)'**
  String get modVlos;

  /// No description provided for @modVlosDesc.
  ///
  /// In en, this message translates to:
  /// **'Within the pilot\'s visual line of sight, daytime. The baseline Open Category operation.'**
  String get modVlosDesc;

  /// No description provided for @modEvlos.
  ///
  /// In en, this message translates to:
  /// **'Extended visual (EVLOS)'**
  String get modEvlos;

  /// No description provided for @modEvlosDesc.
  ///
  /// In en, this message translates to:
  /// **'Visual range assisted by observers. Requires a registered operator.'**
  String get modEvlosDesc;

  /// No description provided for @modBvlos.
  ///
  /// In en, this message translates to:
  /// **'BVLOS / FPV'**
  String get modBvlos;

  /// No description provided for @modBvlosDesc.
  ///
  /// In en, this message translates to:
  /// **'Beyond visual line of sight (including immersive FPV without an observer). Requires operational authorization (Specific Category).'**
  String get modBvlosDesc;

  /// No description provided for @modNight.
  ///
  /// In en, this message translates to:
  /// **'Night flight'**
  String get modNight;

  /// No description provided for @modNightDesc.
  ///
  /// In en, this message translates to:
  /// **'Operation at night. Requires operational authorization (Specific Category).'**
  String get modNightDesc;

  /// No description provided for @modOverPeople.
  ///
  /// In en, this message translates to:
  /// **'Over people'**
  String get modOverPeople;

  /// No description provided for @modOverPeopleDesc.
  ///
  /// In en, this message translates to:
  /// **'Flight over people or crowds. Requires operational authorization (Specific Category).'**
  String get modOverPeopleDesc;

  /// No description provided for @zcControlled.
  ///
  /// In en, this message translates to:
  /// **'Controlled airspace'**
  String get zcControlled;

  /// No description provided for @zcProhibited.
  ///
  /// In en, this message translates to:
  /// **'Prohibited area'**
  String get zcProhibited;

  /// No description provided for @zcRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted area'**
  String get zcRestricted;

  /// No description provided for @zcPark.
  ///
  /// In en, this message translates to:
  /// **'Protected natural area'**
  String get zcPark;

  /// No description provided for @zcInfra.
  ///
  /// In en, this message translates to:
  /// **'Critical infrastructure'**
  String get zcInfra;

  /// No description provided for @zcOpen.
  ///
  /// In en, this message translates to:
  /// **'Open area'**
  String get zcOpen;

  /// No description provided for @resRecSummary.
  ///
  /// In en, this message translates to:
  /// **'Recreational flight in the Open Category needs no license. Drones under 250 g are essentially deregulated. Keep VLOS, daytime, max 122 m and away from people.'**
  String get resRecSummary;

  /// No description provided for @resRegSummary.
  ///
  /// In en, this message translates to:
  /// **'Register as an operator with ANAC. Registration enables full Open Category operation and is the first step to request Specific Category authorizations.'**
  String get resRegSummary;

  /// No description provided for @resComSummary.
  ///
  /// In en, this message translates to:
  /// **'For commercial or higher-risk operations (Specific Category) you need an ANAC operational authorization: risk assessment (SORA) and an operations manual.'**
  String get resComSummary;

  /// No description provided for @resSpecSummary.
  ///
  /// In en, this message translates to:
  /// **'To fly in controlled airspace, near an aerodrome or heliport, or in a restricted area you need a case-by-case permit, even if you hold a commercial authorisation.'**
  String get resSpecSummary;

  /// No description provided for @r1Title.
  ///
  /// In en, this message translates to:
  /// **'Drone regulations (ANAC)'**
  String get r1Title;

  /// No description provided for @r1Desc.
  ///
  /// In en, this message translates to:
  /// **'Official summary of Resolution 550/2025 and RAAC 100.'**
  String get r1Desc;

  /// No description provided for @r2Title.
  ///
  /// In en, this message translates to:
  /// **'Basic operating rules'**
  String get r2Title;

  /// No description provided for @r2Desc.
  ///
  /// In en, this message translates to:
  /// **'VLOS, daytime, up to 122 m above ground, without flying over people or crowds.'**
  String get r2Desc;

  /// No description provided for @r3Title.
  ///
  /// In en, this message translates to:
  /// **'RPA / RPAS — ANAC procedures'**
  String get r3Title;

  /// No description provided for @r3Desc.
  ///
  /// In en, this message translates to:
  /// **'Official remotely-piloted aircraft page: registration and requirements.'**
  String get r3Desc;

  /// No description provided for @r4Title.
  ///
  /// In en, this message translates to:
  /// **'Trámites a Distancia (TAD)'**
  String get r4Title;

  /// No description provided for @r4Desc.
  ///
  /// In en, this message translates to:
  /// **'The State\'s platform to start registration and authorization procedures online.'**
  String get r4Desc;

  /// No description provided for @r5Title.
  ///
  /// In en, this message translates to:
  /// **'Operational authorization (Specific Category)'**
  String get r5Title;

  /// No description provided for @r5Desc.
  ///
  /// In en, this message translates to:
  /// **'Requirements for night, urban or BVLOS flight. Handled by ANAC.'**
  String get r5Desc;

  /// No description provided for @r6Title.
  ///
  /// In en, this message translates to:
  /// **'Contact ANAC'**
  String get r6Title;

  /// No description provided for @r6Desc.
  ///
  /// In en, this message translates to:
  /// **'Questions about certifications and operational authorizations.'**
  String get r6Desc;

  /// No description provided for @r7Title.
  ///
  /// In en, this message translates to:
  /// **'Controlled airspace (ATC)'**
  String get r7Title;

  /// No description provided for @r7Desc.
  ///
  /// In en, this message translates to:
  /// **'Coordination with the air traffic control unit of the airport.'**
  String get r7Desc;

  /// No description provided for @r8Title.
  ///
  /// In en, this message translates to:
  /// **'Protected natural areas (APN)'**
  String get r8Title;

  /// No description provided for @r8Desc.
  ///
  /// In en, this message translates to:
  /// **'Permit from the National Parks Administration to fly in national parks.'**
  String get r8Desc;

  /// No description provided for @r9Title.
  ///
  /// In en, this message translates to:
  /// **'NOTAM / AIP'**
  String get r9Title;

  /// No description provided for @r9Desc.
  ///
  /// In en, this message translates to:
  /// **'Check notices to airmen and the aeronautical information publication before each flight.'**
  String get r9Desc;

  /// No description provided for @plannedAltitude.
  ///
  /// In en, this message translates to:
  /// **'Planned altitude'**
  String get plannedAltitude;

  /// No description provided for @plannedAltitudeHintOpen.
  ///
  /// In en, this message translates to:
  /// **'The Open Category goes up to 122 m. Zones you cross on the way up count too.'**
  String get plannedAltitudeHintOpen;

  /// No description provided for @plannedAltitudeHintExtended.
  ///
  /// In en, this message translates to:
  /// **'Above 122 m you need a Specific Category authorisation from ANAC, or a written permit that states your maximum altitude.'**
  String get plannedAltitudeHintExtended;

  /// No description provided for @altitudeMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m AGL'**
  String altitudeMeters(String meters);

  /// No description provided for @zoneVerticalUnknown.
  ///
  /// In en, this message translates to:
  /// **'Treated as active at every altitude.'**
  String get zoneVerticalUnknown;

  /// No description provided for @zoneVerticalRangeAgl.
  ///
  /// In en, this message translates to:
  /// **'{lower}–{upper} m above ground'**
  String zoneVerticalRangeAgl(Object lower, Object upper);

  /// No description provided for @zoneVerticalFloorAgl.
  ///
  /// In en, this message translates to:
  /// **'From {lower} m above ground'**
  String zoneVerticalFloorAgl(Object lower);

  /// No description provided for @zoneVerticalCeilingAgl.
  ///
  /// In en, this message translates to:
  /// **'Up to {upper} m above ground'**
  String zoneVerticalCeilingAgl(Object upper);

  /// No description provided for @zoneVerticalFloorMsl.
  ///
  /// In en, this message translates to:
  /// **'From about {lower} m above sea level'**
  String zoneVerticalFloorMsl(Object lower);

  /// No description provided for @zoneVerticalCeilingMsl.
  ///
  /// In en, this message translates to:
  /// **'Up to about {upper} m above sea level'**
  String zoneVerticalCeilingMsl(Object upper);

  /// No description provided for @zonesSkippedByAltitude.
  ///
  /// In en, this message translates to:
  /// **'Zones outside your altitude'**
  String get zonesSkippedByAltitude;

  /// No description provided for @mslGroundElevationDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Heights above sea level are compared as if the ground were at sea level. In the mountains the result may be wrong; check the AIP.'**
  String get mslGroundElevationDisclaimer;

  /// No description provided for @flightNotPossibleHere.
  ///
  /// In en, this message translates to:
  /// **'No standard authorisation allows flying here.'**
  String get flightNotPossibleHere;

  /// No description provided for @controlledAirspaceCoordination.
  ///
  /// In en, this message translates to:
  /// **'Coordinate with ATC before flying. Your authorisation doesn\'t replace clearance from the tower.'**
  String get controlledAirspaceCoordination;

  /// No description provided for @permCommercialConfigHint.
  ///
  /// In en, this message translates to:
  /// **'Specific Category. Doesn\'t replace ATC or site permission.'**
  String get permCommercialConfigHint;

  /// No description provided for @permSpecialConfigHint.
  ///
  /// In en, this message translates to:
  /// **'You already have approval for this place.'**
  String get permSpecialConfigHint;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLoginTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Need an account? Sign up'**
  String get authSignUpPrompt;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authHandle.
  ///
  /// In en, this message translates to:
  /// **'Handle'**
  String get authHandle;

  /// No description provided for @authDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get authDisplayName;

  /// No description provided for @authAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authAccount;

  /// No description provided for @authLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get authLogOut;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogIn;

  /// No description provided for @authLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log in. Check your credentials and connection.'**
  String get authLoginFailed;

  /// No description provided for @authContinueWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Continue without account'**
  String get authContinueWithoutAccount;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading zones…'**
  String get splashLoading;

  /// No description provided for @weatherWind.
  ///
  /// In en, this message translates to:
  /// **'Wind {speed} m/s · gusts {gust} m/s'**
  String weatherWind(Object speed, Object gust);

  /// No description provided for @weatherDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Guidance only. The pilot is responsible under RAAC 100.'**
  String get weatherDisclaimer;

  /// No description provided for @weatherReasonSmnAlert.
  ///
  /// In en, this message translates to:
  /// **'Active weather alert (SMN)'**
  String get weatherReasonSmnAlert;

  /// No description provided for @weatherReasonWindHigh.
  ///
  /// In en, this message translates to:
  /// **'Wind too strong for safe flight'**
  String get weatherReasonWindHigh;

  /// No description provided for @weatherReasonWindElevated.
  ///
  /// In en, this message translates to:
  /// **'Strong wind for light drones'**
  String get weatherReasonWindElevated;

  /// No description provided for @weatherReasonWindModerate.
  ///
  /// In en, this message translates to:
  /// **'Take care: moderate wind'**
  String get weatherReasonWindModerate;

  /// No description provided for @weatherReasonFavorable.
  ///
  /// In en, this message translates to:
  /// **'Favorable conditions'**
  String get weatherReasonFavorable;

  /// No description provided for @mapWindOverlayToggle.
  ///
  /// In en, this message translates to:
  /// **'Show wind gusts'**
  String get mapWindOverlayToggle;

  /// No description provided for @mapWindLegendTitle.
  ///
  /// In en, this message translates to:
  /// **'Wind gusts (10 m)'**
  String get mapWindLegendTitle;

  /// No description provided for @weatherLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading weather…'**
  String get weatherLoading;

  /// No description provided for @weatherFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'The zone answer still applies.'**
  String get weatherFetchFailed;

  /// No description provided for @weatherNetworkTimeout.
  ///
  /// In en, this message translates to:
  /// **'Weather timed out. Try again in a moment.'**
  String get weatherNetworkTimeout;

  /// No description provided for @weatherRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Weather service is busy. Wait a minute and try again.'**
  String get weatherRateLimited;

  /// No description provided for @weatherUpstreamUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The weather service is down. The zone answer still applies.'**
  String get weatherUpstreamUnavailable;

  /// No description provided for @zoneFeedStale.
  ///
  /// In en, this message translates to:
  /// **'Zone data is from {date}. Until it is updated, the app can\'t say a place is clear.'**
  String zoneFeedStale(DateTime date);

  /// No description provided for @zoneFeedStaleUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'The age of the zone data is unknown. Until it is updated, the app can\'t say a place is clear.'**
  String get zoneFeedStaleUnknownDate;

  /// No description provided for @weatherAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts'**
  String get weatherAlertsTitle;

  /// No description provided for @weatherAlertSave.
  ///
  /// In en, this message translates to:
  /// **'Alert me here'**
  String get weatherAlertSave;

  /// No description provided for @weatherAlertSaved.
  ///
  /// In en, this message translates to:
  /// **'Weather alert saved.'**
  String get weatherAlertSaved;

  /// No description provided for @weatherAlertLabel.
  ///
  /// In en, this message translates to:
  /// **'Location name'**
  String get weatherAlertLabel;

  /// No description provided for @weatherAlertEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved weather alerts.'**
  String get weatherAlertEmpty;

  /// No description provided for @weatherAlertWindThreshold.
  ///
  /// In en, this message translates to:
  /// **'Wind alert at {speed} m/s'**
  String weatherAlertWindThreshold(Object speed);

  /// No description provided for @socialFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Follow pilots to see their checks here.'**
  String get socialFeedEmpty;

  /// No description provided for @socialCreatePostMediaHint.
  ///
  /// In en, this message translates to:
  /// **'A snapshot from your fly check will be attached when you publish.'**
  String get socialCreatePostMediaHint;

  /// No description provided for @socialFeedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the feed.'**
  String get socialFeedLoadFailed;

  /// No description provided for @socialFeedOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing saved posts'**
  String get socialFeedOffline;

  /// No description provided for @socialShareFlyCheck.
  ///
  /// In en, this message translates to:
  /// **'Share fly check'**
  String get socialShareFlyCheck;

  /// No description provided for @socialCreatePostTitle.
  ///
  /// In en, this message translates to:
  /// **'Share fly check'**
  String get socialCreatePostTitle;

  /// No description provided for @socialCaptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get socialCaptionLabel;

  /// No description provided for @socialPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get socialPublish;

  /// No description provided for @socialPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get socialPostTitle;

  /// No description provided for @socialPostLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this post.'**
  String get socialPostLoadFailed;

  /// No description provided for @socialComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get socialComments;

  /// No description provided for @socialCommentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get socialCommentsEmpty;

  /// No description provided for @socialCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get socialCommentHint;

  /// No description provided for @socialFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get socialFollow;

  /// No description provided for @socialFollowRequest.
  ///
  /// In en, this message translates to:
  /// **'Request follow'**
  String get socialFollowRequest;

  /// No description provided for @socialPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get socialPosts;

  /// No description provided for @socialProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this profile.'**
  String get socialProfileLoadFailed;

  /// No description provided for @socialProfilePostsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posts yet.'**
  String get socialProfilePostsEmpty;

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @exploreResourcesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permits, guides, and official links'**
  String get exploreResourcesSubtitle;

  /// No description provided for @messagesRequiresAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your messages.'**
  String get messagesRequiresAuth;

  /// No description provided for @messagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get messagesEmpty;

  /// No description provided for @messagesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your messages with other pilots will appear here.'**
  String get messagesEmptySubtitle;

  /// No description provided for @messagesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your messages.'**
  String get messagesLoadFailed;

  /// No description provided for @chatLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this conversation.'**
  String get chatLoadFailed;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get chatEmpty;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Message…'**
  String get chatInputHint;

  /// No description provided for @socialMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get socialMessage;

  /// No description provided for @socialMessageOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start this conversation.'**
  String get socialMessageOpenFailed;

  /// No description provided for @notificationPrefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get notificationPrefsTitle;

  /// No description provided for @notificationPrefsFollows.
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get notificationPrefsFollows;

  /// No description provided for @notificationPrefsMessages.
  ///
  /// In en, this message translates to:
  /// **'Direct messages'**
  String get notificationPrefsMessages;

  /// No description provided for @notificationPrefsComments.
  ///
  /// In en, this message translates to:
  /// **'Comments on your posts'**
  String get notificationPrefsComments;

  /// No description provided for @notificationPrefsWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts'**
  String get notificationPrefsWeather;

  /// No description provided for @notificationPrefsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load notification settings.'**
  String get notificationPrefsLoadFailed;

  /// No description provided for @profileSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your profile, posts, and saved alerts.'**
  String get profileSignInPrompt;

  /// No description provided for @socialFlyCheckMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing fly-check data.'**
  String get socialFlyCheckMissing;

  /// No description provided for @socialReelRetryVideo.
  ///
  /// In en, this message translates to:
  /// **'Retry video'**
  String get socialReelRetryVideo;

  /// No description provided for @flightDataSourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Where our data comes from'**
  String get flightDataSourcesTitle;

  /// No description provided for @flightDataSourcesHowWeDecideTitle.
  ///
  /// In en, this message translates to:
  /// **'How we decide if you can fly'**
  String get flightDataSourcesHowWeDecideTitle;

  /// No description provided for @flightDataSourcesHowWeDecideBody.
  ///
  /// In en, this message translates to:
  /// **'When you tap the map, we check which zones contain that point at your planned altitude, and whether your permit and type of flight are allowed in each one. The altitude and line-of-sight rules come from ANAC Resolution 550/2025 and RAAC 100.'**
  String get flightDataSourcesHowWeDecideBody;

  /// No description provided for @flightDataSourcesPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your permission and modality'**
  String get flightDataSourcesPermissionsTitle;

  /// No description provided for @flightDataSourcesPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'You choose your permit in the app; it is not checked against any registry. The categories follow ANAC Resolution 550/2025 and RAAC 100.'**
  String get flightDataSourcesPermissionsBody;

  /// No description provided for @flightDataSourcesZonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Restriction zones'**
  String get flightDataSourcesZonesTitle;

  /// No description provided for @flightDataSourcesZoneMadhelTitle.
  ///
  /// In en, this message translates to:
  /// **'ANAC MADHEL'**
  String get flightDataSourcesZoneMadhelTitle;

  /// No description provided for @flightDataSourcesZoneMadhelBody.
  ///
  /// In en, this message translates to:
  /// **'Aerodromes and heliports. An aerodrome\'s zone is measured from its runway thresholds, or from the published position when they are not known.'**
  String get flightDataSourcesZoneMadhelBody;

  /// No description provided for @flightDataSourcesZoneOpenAipTitle.
  ///
  /// In en, this message translates to:
  /// **'OpenAIP'**
  String get flightDataSourcesZoneOpenAipTitle;

  /// No description provided for @flightDataSourcesZoneOpenAipBody.
  ///
  /// In en, this message translates to:
  /// **'Airspace maintained by the community, with its published outline.'**
  String get flightDataSourcesZoneOpenAipBody;

  /// No description provided for @flightDataSourcesZoneCuratedTitle.
  ///
  /// In en, this message translates to:
  /// **'Government sites and infrastructure'**
  String get flightDataSourcesZoneCuratedTitle;

  /// No description provided for @flightDataSourcesZoneCuratedBody.
  ///
  /// In en, this message translates to:
  /// **'Outlines and positions from IGN and OpenStreetMap, and some measured on satellite images. Sites with a position and no outline are shown as a circle.'**
  String get flightDataSourcesZoneCuratedBody;

  /// No description provided for @flightDataSourcesZoneFeedBody.
  ///
  /// In en, this message translates to:
  /// **'Our server joins these sources. The app downloads them when it is online, and otherwise uses the last saved copy.'**
  String get flightDataSourcesZoneFeedBody;

  /// No description provided for @flightDataSourcesWeatherOpenMeteoTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-Meteo'**
  String get flightDataSourcesWeatherOpenMeteoTitle;

  /// No description provided for @flightDataSourcesWeatherOpenMeteoBody.
  ///
  /// In en, this message translates to:
  /// **'Wind and gusts (DWD ICON model).'**
  String get flightDataSourcesWeatherOpenMeteoBody;

  /// No description provided for @flightDataSourcesWeatherSmnTitle.
  ///
  /// In en, this message translates to:
  /// **'SMN'**
  String get flightDataSourcesWeatherSmnTitle;

  /// No description provided for @flightDataSourcesWeatherSmnBody.
  ///
  /// In en, this message translates to:
  /// **'Official weather alerts.'**
  String get flightDataSourcesWeatherSmnBody;

  /// No description provided for @flightDataSourcesDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Zones may be incomplete or out of date. The Buenos Aires helicopter corridors, the Sarmiento corridor in Córdoba and public buildings that are not in OpenStreetMap are missing. ANAC, the aerodromes, the NOTAMs and the AIP are the authoritative sources.'**
  String get flightDataSourcesDisclaimer;

  /// No description provided for @flightDataSourcesSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Zones, permissions framework, search, and weather'**
  String get flightDataSourcesSettingsSubtitle;

  /// No description provided for @flightDataSourcesMapLink.
  ///
  /// In en, this message translates to:
  /// **'Where does this data come from?'**
  String get flightDataSourcesMapLink;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How we handle your data'**
  String get privacyPolicySubtitle;

  /// No description provided for @goToMap.
  ///
  /// In en, this message translates to:
  /// **'Go to the map'**
  String get goToMap;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);

  /// No description provided for @reasonInsideZone.
  ///
  /// In en, this message translates to:
  /// **'It is inside {zone}, which your permit doesn\'t cover.'**
  String reasonInsideZone(String zone);

  /// No description provided for @reasonInsideZoneMore.
  ///
  /// In en, this message translates to:
  /// **'It is inside {zone} and {count, plural, =1{1 more zone} other{{count} more zones}} your permit doesn\'t cover.'**
  String reasonInsideZoneMore(String zone, int count);

  /// No description provided for @reasonClosedZone.
  ///
  /// In en, this message translates to:
  /// **'{category}: {zone}. No standard permit covers it.'**
  String reasonClosedZone(String category, String zone);

  /// No description provided for @reasonHeight.
  ///
  /// In en, this message translates to:
  /// **'At {min}–{max} m you enter this zone: {zone}.'**
  String reasonHeight(int min, int max, String zone);

  /// No description provided for @reasonNoZones.
  ///
  /// In en, this message translates to:
  /// **'No restricted zones registered at this point.'**
  String get reasonNoZones;

  /// No description provided for @reasonClearBelow.
  ///
  /// In en, this message translates to:
  /// **'No zones registered up to {max} m. Above that you enter this one: {zone}.'**
  String reasonClearBelow(int max, String zone);

  /// No description provided for @reasonCovered.
  ///
  /// In en, this message translates to:
  /// **'Your permit covers every zone at this point.'**
  String get reasonCovered;

  /// No description provided for @reasonCoveredAtc.
  ///
  /// In en, this message translates to:
  /// **'Your permit covers every zone at this point. Coordinate with ATC before flying.'**
  String get reasonCoveredAtc;

  /// No description provided for @reasonDataOld.
  ///
  /// In en, this message translates to:
  /// **'The zone data is from {date}. Check the AIP and NOTAMs before flying.'**
  String reasonDataOld(DateTime date);

  /// No description provided for @reasonDataOldUnknown.
  ///
  /// In en, this message translates to:
  /// **'We don\'t know how old the zone data is. Check the AIP and NOTAMs before flying.'**
  String get reasonDataOldUnknown;

  /// No description provided for @withThisFlight.
  ///
  /// In en, this message translates to:
  /// **'{place}, with this flight'**
  String withThisFlight(String place);

  /// No description provided for @heightAdviceAllowed.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} m you can fly'**
  String heightAdviceAllowed(int max);

  /// No description provided for @heightAdviceCovered.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} m your permit covers the flight'**
  String heightAdviceCovered(int max);

  /// No description provided for @heightAdviceBody.
  ///
  /// In en, this message translates to:
  /// **'{zone} starts at {max} m above ground.'**
  String heightAdviceBody(String zone, int max);

  /// No description provided for @heightAdviceAction.
  ///
  /// In en, this message translates to:
  /// **'Change my flight to {min}–{max} m'**
  String heightAdviceAction(int min, int max);

  /// No description provided for @answerChangesAt.
  ///
  /// In en, this message translates to:
  /// **'The answer changes at {max} m, where this zone starts: {zone}.'**
  String answerChangesAt(int max, String zone);

  /// No description provided for @whoCanAuthorise.
  ///
  /// In en, this message translates to:
  /// **'Who can authorise it'**
  String get whoCanAuthorise;

  /// No description provided for @authorityAtc.
  ///
  /// In en, this message translates to:
  /// **'air traffic control (ATC)'**
  String get authorityAtc;

  /// No description provided for @authorityParks.
  ///
  /// In en, this message translates to:
  /// **'the National Parks Administration'**
  String get authorityParks;

  /// No description provided for @authorityAerodrome.
  ///
  /// In en, this message translates to:
  /// **'the head of the aerodrome'**
  String get authorityAerodrome;

  /// No description provided for @authorityHeliport.
  ///
  /// In en, this message translates to:
  /// **'the owner of each heliport'**
  String get authorityHeliport;

  /// No description provided for @authorityFacility.
  ///
  /// In en, this message translates to:
  /// **'the operator of the facility'**
  String get authorityFacility;

  /// No description provided for @authorityArea.
  ///
  /// In en, this message translates to:
  /// **'the authority in charge of the area'**
  String get authorityArea;

  /// No description provided for @minimumPermit.
  ///
  /// In en, this message translates to:
  /// **'Minimum required: {label}.'**
  String minimumPermit(String label);

  /// No description provided for @commercialNotEnough.
  ///
  /// In en, this message translates to:
  /// **'A commercial authorisation alone isn\'t enough.'**
  String get commercialNotEnough;

  /// No description provided for @zonesHere.
  ///
  /// In en, this message translates to:
  /// **'Zones at this point ({count})'**
  String zonesHere(int count);

  /// No description provided for @zoneRadius.
  ///
  /// In en, this message translates to:
  /// **'{km} km radius'**
  String zoneRadius(String km);

  /// No description provided for @zoneNameCtr.
  ///
  /// In en, this message translates to:
  /// **'{name} control zone'**
  String zoneNameCtr(String name);

  /// No description provided for @zoneNameTma.
  ///
  /// In en, this message translates to:
  /// **'{name} terminal area'**
  String zoneNameTma(String name);

  /// No description provided for @zoneNameAtz.
  ///
  /// In en, this message translates to:
  /// **'{name} aerodrome traffic zone'**
  String zoneNameAtz(String name);

  /// No description provided for @zoneNameHeliport.
  ///
  /// In en, this message translates to:
  /// **'{name} heliport'**
  String zoneNameHeliport(String name);

  /// No description provided for @heliportsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 heliport} other{{count} heliports}}'**
  String heliportsCount(int count);

  /// No description provided for @heliportNearest.
  ///
  /// In en, this message translates to:
  /// **'the nearest at {km} km'**
  String heliportNearest(String km);

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on the map'**
  String get showOnMap;

  /// No description provided for @backToAnswer.
  ///
  /// In en, this message translates to:
  /// **'Back to the answer'**
  String get backToAnswer;

  /// No description provided for @zoneOfficialName.
  ///
  /// In en, this message translates to:
  /// **'Official name: {name}'**
  String zoneOfficialName(String name);

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @zoneDataDate.
  ///
  /// In en, this message translates to:
  /// **'Zone data from {date}'**
  String zoneDataDate(DateTime date);

  /// No description provided for @zoneDataDateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Zone data of unknown date'**
  String get zoneDataDateUnknown;

  /// No description provided for @staleTitle.
  ///
  /// In en, this message translates to:
  /// **'Data from {date}: out of date'**
  String staleTitle(DateTime date);

  /// No description provided for @staleTitleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Data of unknown date'**
  String get staleTitleUnknown;

  /// No description provided for @guidanceOnly.
  ///
  /// In en, this message translates to:
  /// **'Guidance only. Always check with ANAC before flying.'**
  String get guidanceOnly;

  /// No description provided for @beforeTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Before take-off'**
  String get beforeTakeOff;

  /// No description provided for @mapPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Can I fly here?'**
  String get mapPromptTitle;

  /// No description provided for @mapPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the map or search for a place.'**
  String get mapPromptBody;

  /// No description provided for @checkMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Check my location'**
  String get checkMyLocation;

  /// No description provided for @locating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locating;

  /// No description provided for @flightSetup.
  ///
  /// In en, this message translates to:
  /// **'Your flight'**
  String get flightSetup;

  /// No description provided for @seeZonesAndPermits.
  ///
  /// In en, this message translates to:
  /// **'See zones and permits'**
  String get seeZonesAndPermits;

  /// No description provided for @seeDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get seeDetails;

  /// No description provided for @hideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get hideDetails;

  /// No description provided for @locationDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'We can\'t see your location'**
  String get locationDeniedTitle;

  /// No description provided for @locationDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow location in the phone settings, or tap a point on the map.'**
  String get locationDeniedBody;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @mapLegend.
  ///
  /// In en, this message translates to:
  /// **'Map key'**
  String get mapLegend;

  /// No description provided for @legendRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted area, aerodrome or heliport'**
  String get legendRestricted;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @basemapUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The map background isn\'t loading.'**
  String get basemapUnavailableTitle;

  /// No description provided for @basemapUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Zones and answers still work with the saved data.'**
  String get basemapUnavailableBody;

  /// No description provided for @windLegendMax.
  ///
  /// In en, this message translates to:
  /// **'{max} m/s or more'**
  String windLegendMax(int max);

  /// No description provided for @altitudeAboveGround.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} m above ground'**
  String altitudeAboveGround(int min, int max);

  /// No description provided for @lowestAltitude.
  ///
  /// In en, this message translates to:
  /// **'Lowest altitude'**
  String get lowestAltitude;

  /// No description provided for @highestAltitude.
  ///
  /// In en, this message translates to:
  /// **'Highest altitude'**
  String get highestAltitude;

  /// No description provided for @lockedRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires: {category}'**
  String lockedRequires(String category);

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searching;

  /// No description provided for @searchFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search'**
  String get searchFailedTitle;

  /// No description provided for @searchFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection. The map still works: you can tap a point.'**
  String get searchFailedBody;

  /// No description provided for @searchNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or tap the point on the map.'**
  String get searchNoResultsBody;

  /// No description provided for @settingsSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsSectionApp;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Data and rules'**
  String get settingsSectionData;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @dataFreshness.
  ///
  /// In en, this message translates to:
  /// **'Zones updated on {date}. After {days} days without an update, the app answers “Not sure”.'**
  String dataFreshness(DateTime date, int days);

  /// No description provided for @dataFreshnessOld.
  ///
  /// In en, this message translates to:
  /// **'Zones updated on {date}, more than {days} days ago. Until they are updated, the app answers “Not sure” where it finds no restriction.'**
  String dataFreshnessOld(DateTime date, int days);

  /// No description provided for @dataFreshnessUnknown.
  ///
  /// In en, this message translates to:
  /// **'We don\'t know when the zones were last updated. The app answers “Not sure” where it finds no restriction.'**
  String get dataFreshnessUnknown;

  /// No description provided for @otherPermits.
  ///
  /// In en, this message translates to:
  /// **'Other permits'**
  String get otherPermits;

  /// No description provided for @allPermits.
  ///
  /// In en, this message translates to:
  /// **'Permits'**
  String get allPermits;

  /// No description provided for @flightDataSourcesZoneAipTitle.
  ///
  /// In en, this message translates to:
  /// **'ANAC AIP'**
  String get flightDataSourcesZoneAipTitle;

  /// No description provided for @flightDataSourcesZoneAipBody.
  ///
  /// In en, this message translates to:
  /// **'Control zones, prohibited areas and restricted areas, with their published outline. Some stretches along streets, railways and the coast are simplified. The project calculates the approach surfaces from the runways and the terrain.'**
  String get flightDataSourcesZoneAipBody;

  /// No description provided for @flightDataSourcesZoneParksTitle.
  ///
  /// In en, this message translates to:
  /// **'National parks'**
  String get flightDataSourcesZoneParksTitle;

  /// No description provided for @flightDataSourcesZoneParksBody.
  ///
  /// In en, this message translates to:
  /// **'Boundaries from the Instituto Geográfico Nacional (IGN).'**
  String get flightDataSourcesZoneParksBody;

  /// No description provided for @flightDataSourcesOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather and search'**
  String get flightDataSourcesOtherTitle;

  /// No description provided for @flightDataSourcesOsmTitle.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap'**
  String get flightDataSourcesOsmTitle;

  /// No description provided for @flightDataSourcesOsmBody.
  ///
  /// In en, this message translates to:
  /// **'Sites, power lines, runways and borders used in the zones, and city and address search. Data © OpenStreetMap contributors, under the ODbL licence.'**
  String get flightDataSourcesOsmBody;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Where to Fly'**
  String get appName;

  /// No description provided for @authSignUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account. Check your details and connection.'**
  String get authSignUpFailed;

  /// No description provided for @weatherAlertSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the alert.'**
  String get weatherAlertSaveFailed;

  /// No description provided for @weatherAlertsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your weather alerts.'**
  String get weatherAlertsFailed;

  /// No description provided for @findPilots.
  ///
  /// In en, this message translates to:
  /// **'Find pilots'**
  String get findPilots;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @exploreEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Type the exact username to open the profile.'**
  String get exploreEmptyBody;

  /// No description provided for @commentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments} =1{1 comment} other{{count} comments}}'**
  String commentsCount(int count);

  /// No description provided for @socialFeedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get socialFeedEmptyTitle;

  /// No description provided for @socialCreatePostFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not publish. Try again.'**
  String get socialCreatePostFailed;

  /// No description provided for @socialFollowFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request. Try again.'**
  String get socialFollowFailed;

  /// No description provided for @socialCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the comment. Try again.'**
  String get socialCommentFailed;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message. Try again.'**
  String get chatSendFailed;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo not available'**
  String get photoUnavailable;

  /// No description provided for @videoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video not available'**
  String get videoUnavailable;

  /// No description provided for @selectedPoint.
  ///
  /// In en, this message translates to:
  /// **'Selected point'**
  String get selectedPoint;

  /// No description provided for @reasonNoZonesAtHeight.
  ///
  /// In en, this message translates to:
  /// **'No restricted zones registered at this point between {min} and {max} m.'**
  String reasonNoZonesAtHeight(int min, int max);

  /// No description provided for @authorityAnac.
  ///
  /// In en, this message translates to:
  /// **'ANAC'**
  String get authorityAnac;

  /// No description provided for @zoneNameUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed zone'**
  String get zoneNameUnnamed;

  /// No description provided for @reasonUnknownHeight.
  ///
  /// In en, this message translates to:
  /// **'Some zones start at a height above sea level that cannot be compared with yours exactly.'**
  String get reasonUnknownHeight;

  /// No description provided for @altitudeBand.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} m'**
  String altitudeBand(int min, int max);

  /// No description provided for @weatherUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Weather not available'**
  String get weatherUnavailable;

  /// No description provided for @weatherWindOnly.
  ///
  /// In en, this message translates to:
  /// **'Wind {speed} m/s'**
  String weatherWindOnly(String speed);

  /// No description provided for @generalRules.
  ///
  /// In en, this message translates to:
  /// **'General rules: fly in daylight, keep the drone in sight, stay below 122 m and away from people.'**
  String get generalRules;

  /// No description provided for @licenseMapData.
  ///
  /// In en, this message translates to:
  /// **'Map data'**
  String get licenseMapData;

  /// No description provided for @licenseZones.
  ///
  /// In en, this message translates to:
  /// **'Flight restriction zones'**
  String get licenseZones;

  /// No description provided for @licensePlaceSearch.
  ///
  /// In en, this message translates to:
  /// **'Place search'**
  String get licensePlaceSearch;

  /// No description provided for @licenseWeatherOverlay.
  ///
  /// In en, this message translates to:
  /// **'Weather overlay'**
  String get licenseWeatherOverlay;

  /// No description provided for @licenseWeatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts'**
  String get licenseWeatherAlerts;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
