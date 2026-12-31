import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/map_camera_controller.dart';

/// Checks the point of a search result or of the device location, and moves
/// the map there.
class MapSearchListeners extends StatelessWidget {
  const MapSearchListeners({
    required this.searchController,
    required this.searchFocusNode,
    required this.mapController,
    required this.onCheckPoint,
    required this.child,
    super.key,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final MapCameraController mapController;

  /// Checks a point that has no name yet.
  final ValueChanged<LatLng> onCheckPoint;
  final Widget child;

  static const _focusZoom = 12.0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapSearchCubit, MapSearchState>(
      listenWhen: (previous, next) => previous.focusPoint != next.focusPoint,
      listener: (context, state) async {
        final point = state.focusPoint;
        if (point == null) return;
        final searchCubit = context.read<MapSearchCubit>();
        searchController.clear();
        searchFocusNode.unfocus();
        if (state.placeLabel == null) {
          onCheckPoint(point);
        } else {
          searchCubit.dismissResults();
          context.read<MapCubit>().checkPoint(point);
        }
        // The sheet changes size with the answer. Its size is known after the
        // next frame.
        await WidgetsBinding.instance.endOfFrame;
        await mapController.moveTo(point, zoom: _focusZoom);
        searchCubit.clearFocusPoint();
      },
      child: child,
    );
  }
}
