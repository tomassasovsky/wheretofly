import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:location_repository/location_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/view/widgets/map_message.dart';

/// Location errors and the warning for points outside Argentina. It closes by
/// itself after a while, except when a screen reader is on.
class MapTransientMessage extends StatefulWidget {
  const MapTransientMessage({
    required this.locationFailure,
    required this.outsideArgentina,
    super.key,
  });

  final LocationFailure? locationFailure;
  final bool outsideArgentina;

  @override
  State<MapTransientMessage> createState() => _MapTransientMessageState();
}

class _MapTransientMessageState extends State<MapTransientMessage> {
  static const _visibleFor = Duration(seconds: 7);
  Timer? _autoDismiss;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleAutoDismiss();
  }

  @override
  void didUpdateWidget(MapTransientMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locationFailure != widget.locationFailure ||
        oldWidget.outsideArgentina != widget.outsideArgentina) {
      _scheduleAutoDismiss();
    }
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    super.dispose();
  }

  void _scheduleAutoDismiss() {
    _autoDismiss?.cancel();
    if (MediaQuery.accessibleNavigationOf(context)) return;
    if (widget.locationFailure == null && !widget.outsideArgentina) return;
    _autoDismiss = Timer(_visibleFor, _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    context.read<MapSearchCubit>().clearLocationMessages();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = switch (widget.locationFailure) {
      final failure? => _locationErrorMessage(l10n, failure),
      null when widget.outsideArgentina => l10n.outsideArgentina,
      null => null,
    };
    if (message == null) return const SizedBox.shrink();
    return MapMessage(message: message, onClose: _dismiss);
  }

  static String _locationErrorMessage(
    AppLocalizations l10n,
    LocationFailure reason,
  ) {
    return switch (reason) {
      LocationFailure.serviceDisabled => l10n.locationServiceDisabled,
      LocationFailure.permissionDenied => l10n.locationPermissionDenied,
      LocationFailure.permissionDeniedForever =>
        l10n.locationPermissionDeniedForever,
      LocationFailure.unavailable => l10n.locationUnavailable,
    };
  }
}
