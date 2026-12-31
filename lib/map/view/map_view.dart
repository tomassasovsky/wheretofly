import 'dart:async';
import 'dart:math' as math;

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/argentina_map_bounds.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/cubit/map_weather_cubit.dart';
import 'package:where_to_fly/map/map_camera_controller.dart';
import 'package:where_to_fly/map/map_config.dart';
import 'package:where_to_fly/map/map_initializer.dart';
import 'package:where_to_fly/map/map_layout.dart';
import 'package:where_to_fly/map/map_overlay_policy.dart';
import 'package:where_to_fly/map/map_zone_sync.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/map/view/map_search_listeners.dart';
import 'package:where_to_fly/map/view/widgets/answer_sheet.dart';
import 'package:where_to_fly/map/view/widgets/flutter_map_layer.dart';
import 'package:where_to_fly/map/view/widgets/map_controls.dart';
import 'package:where_to_fly/map/view/widgets/map_legend.dart';
import 'package:where_to_fly/map/view/widgets/map_message.dart';
import 'package:where_to_fly/map/view/widgets/map_prompt.dart';
import 'package:where_to_fly/map/view/widgets/map_search_bar.dart';
import 'package:where_to_fly/map/view/widgets/map_transient_message.dart';
import 'package:where_to_fly/map/view/widgets/search_results_overlay.dart';
import 'package:where_to_fly/map/view/widgets/wind_speed_legend.dart';
import 'package:where_to_fly/map/view/widgets/zone_stale_banner.dart';
import 'package:where_to_fly/map/wind_map_config.dart';
import 'package:where_to_fly/settings/settings_cubit.dart';
import 'package:where_to_fly/ui/ui.dart';
import 'package:where_to_fly/zone_sync/zone_sync_service.dart';

/// The map with the search above it and the answer in a sheet below, or beside
/// it on a wide screen.
class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final _mapController = MapCameraController();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _basemapReset = StreamController<void>.broadcast();

  /// Content of the sheet, measured to keep the point above it.
  final _sheetKey = GlobalKey();
  var _showLegend = false;
  var _showWind = false;
  var _expanded = false;
  var _basemapAvailable = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncSheet();
      if (context.read<AuthCubit>().state.isAuthenticated) {
        unawaited(syncMapZonesFromBackend(context));
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mapController.reduceMotion = AppMotion.isReduced(context);
  }

  @override
  void dispose() {
    unawaited(_basemapReset.close());
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  /// The details of a single zone are short and point at the map, so the sheet
  /// does not count as open while they show.
  bool _detailsOpen(MapState state) => _expanded && state.focusedZone == null;

  void _closeSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    context.read<MapSearchCubit>().onQueryChanged('');
  }

  void _clearSelection() {
    _closeSearch();
    setState(() => _expanded = false);
    context.read<MapSearchCubit>().clearSearch();
    context.read<MapWeatherCubit>().clear();
    context.read<MapCubit>().clearSelection();
  }

  void _checkPoint(LatLng point) {
    final searchCubit = context.read<MapSearchCubit>()..clearLocationMessages();
    if (!ArgentinaMapBounds.contains(point)) {
      searchCubit.warnOutsideArgentina();
    }
    searchCubit.dismissResults();
    _searchFocusNode.unfocus();
    context.read<MapCubit>().checkPoint(point);
    unawaited(searchCubit.resolveAddressForPoint(point));
  }

  void _submitSearch() => unawaited(
        context.read<MapSearchCubit>().submitSearch(_searchController.text),
      );

  void _showZone(FlyZone zone) {
    context.read<MapCubit>().focusZone(zone);
    _afterLayout(
      () => unawaited(_mapController.showArea(zone.center, zone.radiusMeters)),
    );
  }

  void _backToAnswer() {
    context.read<MapCubit>().focusZone(null);
    setState(() => _expanded = true);
  }

  void _onSelectionChanged(BuildContext context, MapState state) {
    setState(() => _expanded = false);
    if (state.assessment case final assessment?) {
      AppHaptics.answer(assessment.status.tone);
    }
  }

  /// Runs [action] once the new size of the sheet is known.
  void _afterLayout(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncSheet();
      action();
    });
  }

  void _syncSheet() {
    final resting = MapLayout.restingPadding(context);
    if (MapLayout.isWide(context)) {
      _mapController.setPadding(resting);
      return;
    }
    final box = _sheetKey.currentContext?.findRenderObject() as RenderBox?;
    final height = box?.size.height ?? resting.bottom;
    // With the details open there is little map left, and moving it on every
    // change would only be a distraction.
    if (_detailsOpen(context.read<MapCubit>().state)) return;
    _mapController.setPadding(resting.copyWith(bottom: height));
  }

  void _keepPointVisible(MapState state) {
    final point = state.selectedPoint;
    if (point == null) {
      _afterLayout(() {});
      return;
    }
    _afterLayout(() {
      if (!_expanded) unawaited(_mapController.ensureVisible(point));
    });
  }

  void _onBack({
    required bool searching,
    required MapState state,
  }) {
    if (searching) {
      _closeSearch();
    } else if (state.focusedZone != null) {
      _backToAnswer();
    } else if (_expanded) {
      setState(() => _expanded = false);
    } else {
      _clearSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<SettingsCubit, AppThemeMode>(
      (cubit) => cubit.state.themeMode,
    );
    final brightness = MapInitializer.mapBrightnessFor(context, themeMode);
    return MapSearchListeners(
      searchController: _searchController,
      searchFocusNode: _searchFocusNode,
      mapController: _mapController,
      onCheckPoint: _checkPoint,
      child: MultiBlocListener(
        listeners: [
          BlocListener<MapCubit, MapState>(
            listenWhen: (previous, current) =>
                previous.selectedPoint != current.selectedPoint,
            listener: _onSelectionChanged,
          ),
          BlocListener<MapCubit, MapState>(
            listenWhen: (previous, current) =>
                previous.assessment != current.assessment,
            listener: (_, state) => _keepPointVisible(state),
          ),
        ],
        child: ListenableBuilder(
          listenable: _searchFocusNode,
          builder: (context, _) => BlocBuilder<MapSearchCubit, MapSearchState>(
            builder: (context, search) => BlocBuilder<MapCubit, MapState>(
              builder: (context, state) {
                final searching =
                    _searchFocusNode.hasFocus || search.showResults;
                return PopScope(
                  canPop: !searching && state.selectedPoint == null,
                  onPopInvokedWithResult: (didPop, _) {
                    if (didPop) return;
                    _onBack(searching: searching, state: state);
                  },
                  child: CupertinoPageScaffold(
                    backgroundColor:
                        MapInitializer.placeholderColorFor(brightness),
                    // The keyboard goes over the map. Resizing the map would
                    // load its tiles again while typing.
                    resizeToAvoidBottomInset: false,
                    child: BackdropGroup(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          FlutterMapLayer(
                            controller: _mapController,
                            brightness: brightness,
                            state: state,
                            onTap: _checkPoint,
                            padding: MapLayout.restingPadding(context),
                            showWindLayer: _showWind,
                            basemapReset: _basemapReset.stream,
                            onBasemapAvailable: (available) => setState(
                              () => _basemapAvailable = available,
                            ),
                          ),
                          if (MapLayout.isWide(context))
                            _wideLayout(context, state, search, searching)
                          else
                            _phoneLayout(context, state, search, searching),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _phoneLayout(
    BuildContext context,
    MapState state,
    MapSearchState search,
    bool searching,
  ) {
    final safe = MediaQuery.paddingOf(context);
    final top = safe.top + MapLayout.topInset(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Not the height of the screen: the tab bar can take part of it.
        final height = constraints.maxHeight;
        final openHeight = math.max(height - top, height * 0.5);
        final maxSheet = _detailsOpen(state)
            ? openHeight
            : math.min(openHeight, height * MapLayout.closedSheetShare);
        return Stack(
          fit: StackFit.expand,
          children: [
            // The open details cover this space, and state the date of the data
            // themselves.
            if (!_detailsOpen(state))
              Positioned(
                top: top - AppSpacing.xxs,
                left: safe.left + MapLayout.margin,
                right: safe.right +
                    MapLayout.margin +
                    MapLayout.messagesInset(context),
                child: _Messages(
                  children: _messages(state, search, searching),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _detailsOpen(state)
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: EdgeInsets.fromLTRB(
                            safe.left + MapLayout.margin,
                            0,
                            safe.right + MapLayout.margin,
                            AppSpacing.sm,
                          ),
                          child: LayoutBuilder(
                            builder: (context, space) => Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Expanded(child: _Attribution()),
                                _controls(
                                  search,
                                  room: space.maxHeight - top,
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                _sheet(state, maxHeight: maxSheet, floating: false),
              ],
            ),
            if (_showLegend && !searching)
              Positioned(
                top: top - AppSpacing.xxs,
                left: safe.left + MapLayout.margin,
                right: safe.right +
                    MapLayout.margin +
                    AppSize.mapControl +
                    AppSpacing.xs,
                bottom: safe.bottom + MapLayout.margin,
                child: Align(
                  alignment: Alignment.topRight,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: _legend(),
                  ),
                ),
              ),
            if (searching)
              // The results cover the map, so screen readers skip it.
              BlockSemantics(
                child: ColoredBox(
                  color: context.palette.background,
                  child: Padding(
                    padding: EdgeInsets.only(top: top - AppSpacing.xs),
                    child: _results(search),
                  ),
                ),
              ),
            Positioned(
              top: safe.top + AppSpacing.xs,
              left: safe.left + MapLayout.margin,
              right: safe.right + MapLayout.margin,
              child: _topBar(searching),
            ),
          ],
        );
      },
    );
  }

  Widget _wideLayout(
    BuildContext context,
    MapState state,
    MapSearchState search,
    bool searching,
  ) {
    return SafeArea(
      minimum: const EdgeInsets.all(MapLayout.margin),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: MapLayout.sidePanelWidth,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppSpacing.sm;
                final room = constraints.maxHeight - AppSize.mapControl - gap;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _topBar(searching),
                    const SizedBox(height: gap),
                    Flexible(
                      child: searching
                          ? AppPanel(
                              color: context.palette.background,
                              radius: AppRadius.xl,
                              child: _results(search),
                            )
                          : _sheet(
                              state,
                              maxHeight: math.max(room, 0),
                              floating: true,
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: _Messages(
                      children: _messages(state, search, searching),
                    ),
                  ),
                ),
                if (_showLegend)
                  Positioned(
                    right: AppSize.mapControl + AppSpacing.sm,
                    bottom: 0,
                    top: 0,
                    width: 300,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: _legend(),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: _controls(search),
                ),
                const Align(
                  alignment: Alignment.bottomLeft,
                  child: _Attribution(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar(bool searching) {
    final l10n = AppLocalizations.of(context);
    return _OverlayText(
      child: Row(
        children: [
          Expanded(
            child: MapSearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              active: searching,
              onChanged: context.read<MapSearchCubit>().onQueryChanged,
              onSubmitted: _submitSearch,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          if (searching)
            AppButton(
              label: l10n.cancel,
              style: AppButtonStyle.plain,
              expand: false,
              onPressed: _closeSearch,
            )
          else
            AppPanel(
              radius: AppSize.mapControl / 2,
              child: AppIconButton(
                icon: CupertinoIcons.gear,
                label: l10n.settings,
                size: AppSize.mapControl,
                iconSize: 22,
                onPressed: () => unawaited(
                  const SettingsRoute().push<void>(context),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _results(MapSearchState search) {
    return SearchResultsOverlay(
      searching: search.searching,
      results: search.results,
      error: search.searchError,
      onResultSelected: context.read<MapSearchCubit>().selectResult,
      onRetry: _submitSearch,
      onUseLocation: () {
        _closeSearch();
        unawaited(context.read<MapSearchCubit>().locateMe());
      },
    );
  }

  Widget _controls(
    MapSearchState search, {
    double room = double.infinity,
  }) {
    return MapControls(
      room: room,
      legendOpen: _showLegend,
      locating: search.locating,
      onToggleLegend: () => setState(() => _showLegend = !_showLegend),
      onZoomIn: () => unawaited(_mapController.zoomBy(1)),
      onZoomOut: () => unawaited(_mapController.zoomBy(-1)),
      onLocate: () => unawaited(context.read<MapSearchCubit>().locateMe()),
    );
  }

  Widget _legend() {
    return _OverlayText(
      child: MapLegend(
        onClose: () => setState(() => _showLegend = false),
        windOn: _showWind,
        onWindChanged: WindMapConfig.enabled
            ? (on) => setState(() => _showWind = on)
            : null,
      ),
    );
  }

  Widget _sheet(
    MapState state, {
    required double maxHeight,
    required bool floating,
  }) {
    final zone = state.focusedZone;
    if (zone != null) {
      return ZoneSheet(
        contentKey: _sheetKey,
        zone: zone,
        state: state,
        maxHeight: maxHeight,
        floating: floating,
        onBack: _backToAnswer,
        onClose: _clearSelection,
      );
    }
    if (state.selectedPoint == null || state.assessment == null) {
      return MapPrompt(
        contentKey: _sheetKey,
        maxHeight: maxHeight,
        floating: floating,
      );
    }
    return AnswerSheet(
      contentKey: _sheetKey,
      state: state,
      maxHeight: maxHeight,
      floating: floating,
      expanded: _expanded,
      onExpandedChanged: (expanded) => setState(() => _expanded = expanded),
      onClose: _clearSelection,
      onShowZone: _showZone,
      zoneVersion: context.read<ZoneSyncService>().lastMetadata.version,
    );
  }

  List<Widget> _messages(
    MapState state,
    MapSearchState search,
    bool searching,
  ) {
    if (searching) return const [];
    final l10n = AppLocalizations.of(context);
    final explainedBelow = state.selectedPoint == null &&
        MapPrompt.handles(search.locationFailure);
    return [
      if (state.zonesAreOutdated &&
          MapOverlayPolicy.showStaleBanner(
            searchFocused: _searchFocusNode.hasFocus,
            search: search,
          ))
        ZoneStaleBanner(zonesDate: state.zonesDate),
      if (!explainedBelow &&
          (search.locationFailure != null || search.outsideArgentina))
        MapTransientMessage(
          locationFailure: search.locationFailure,
          outsideArgentina: search.outsideArgentina,
        ),
      if (!_basemapAvailable)
        MapMessage(
          icon: CupertinoIcons.wifi_slash,
          tone: AppTone.neutral,
          title: l10n.basemapUnavailableTitle,
          message: l10n.basemapUnavailableBody,
          actionLabel: l10n.retry,
          onAction: () => _basemapReset.add(null),
        ),
      if (MapOverlayPolicy.showWindLegend(
        windLegendToggleOn: WindMapConfig.enabled && _showWind,
        legendToggleOn: _showLegend,
        search: search,
      ))
        const AppPanel(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: WindSpeedLegend(),
          ),
        ),
    ];
  }
}

/// Limits the text size of what floats over the map.
class _OverlayText extends StatelessWidget {
  const _OverlayText({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: MapLayout.maxOverlayTextScale,
        child: child,
      );
}

class _Messages extends StatelessWidget {
  const _Messages({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _OverlayText(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// Credit that the licence of the map requires.
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Align(
      alignment: Alignment.bottomLeft,
      heightFactor: 1,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Text(MapConfig.attribution, style: context.text.caption),
            ),
          ),
        ),
      ),
    );
  }
}
