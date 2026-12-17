import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sun/daylight/daylight_widget.dart';
import 'package:sun/presentation/uv_index_summary.dart';
import 'package:sun/presentation/uv_indices_list_view.dart';
import 'package:sun/service/location_store.dart';
import 'package:sun/service/uv_index_fetcher.dart';
import 'package:sun/util/hovering_item.dart';
import 'package:sun/util/interpolate_uv_index.dart';
import 'package:sun/uv/uv_damage_estimator.dart';
import 'package:sun/uv/uv_index_time.dart';

class UvIndicesWidget extends StatefulWidget {
  const UvIndicesWidget({super.key});

  @override
  State<UvIndicesWidget> createState() => _UvIndicesWidgetState();
}

class _UvIndicesWidgetState extends State<UvIndicesWidget> {
  final ValueNotifier<UvIndexTime?> selected = ValueNotifier(null);
  final HoveringItem<UvIndexTime> current = HoveringItem(
    UvIndexTime(dateTime: DateTime.now(), uvIndex: 0),
  );
  late final AppLifecycleListener _listener;
  Timer? minuteTick;

  List<int> minutesToBurn = [];
  List<UvIndexTime> uvIndices = [];
  List<UvIndexTime> detailUvIndices = [];

  @override
  void initState() {
    super.initState();
    _onLatLng();
    LocationStore().latLng.addListener(_onLatLng);
    selected.addListener(_onSelected);
    _onMinuteTick();
    _listener = AppLifecycleListener(
      onResume: () {
        _onMinuteTick();
      },
      onPause: () {
        minuteTick?.cancel();
        minuteTick = null;
      },
      onHide: () {
        minuteTick?.cancel();
        minuteTick = null;
      }
    );
  }

  @override
  void dispose() {
    LocationStore().latLng.removeListener(_onLatLng);
    selected.dispose();
    _listener.dispose();
    minuteTick?.cancel();
    super.dispose();
  }

  void _onLatLng() async {
    final latLng = LocationStore().latLng.value;
    if (latLng == null) {
      return;
    }

    final updated = await fetchUvIndices(latLng.x, latLng.y);
    final t0 = updated.first.dateTime.millisecondsSinceEpoch ~/ 60000;
    minutesToBurn = estimatedMinutesBeforeDamage(2, updated);
    uvIndices.clear();
    UvIndexTime? closest;
    for (var i = 0; i < updated.length; i++) {
      final minutes = i == updated.length - 1
          ? null
          : minutesToBurn[updated[i].dateTime.millisecondsSinceEpoch ~/ 60000 -
                t0];
      final uvIndexTime = updated[i].copyWith(minutesToBurn: minutes);
      if (uvIndexTime.dateTime.isAfter(DateTime.now()) &&
          closest == null &&
          uvIndices.isNotEmpty) {
        closest = uvIndices.last;
      }
      uvIndices.add(uvIndexTime);
    }
    selected.value = closest;
    current.value = interpolateUvIndex(DateTime.now(), uvIndices);
    if (mounted) {
      setState(() {});
    }
  }

  void _onSelected() {
    final a = selected.value;
    if (a == null || a == uvIndices.last) {
      detailUvIndices = [];
      return;
    }

    final index = uvIndices.indexOf(a);
    final b = uvIndices[index + 1];
    final t0 = uvIndices.first.dateTime.millisecondsSinceEpoch ~/ 60000;
    final j = a.dateTime.millisecondsSinceEpoch ~/ 60000 - t0;
    detailUvIndices = List.generate(
      61,
      (i) => UvIndexTime(
        dateTime: a.dateTime.add(Duration(minutes: i)),
        uvIndex: a.uvIndex * (60 - i) / 60 + b.uvIndex * i / 60,
        minutesToBurn: minutesToBurn[j + i],
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20.0, top: 10.0),
          child: ValueListenableBuilder(
            valueListenable: current,
            builder: (context, value, child) => UvIndexSummary(data: value),
          ),
        ),
        DaylightWidget(uvIndices: uvIndices, current: current),
        UvIndicesListView(data: uvIndices, selected: selected),
        if (detailUvIndices.isNotEmpty)
          UvIndicesListView(data: detailUvIndices),
      ],
    );
  }

  void _onMinuteTick([Timer? timer]) {
    final now = DateTime.now();
    final duration = Duration(
      milliseconds: 60000 - now.millisecondsSinceEpoch % 60000,
    );
    minuteTick?.cancel();
    minuteTick = Timer(duration, _onMinuteTick);

    if (current.value == current.selected && uvIndices.isNotEmpty) {
      current.value = interpolateUvIndex(DateTime.now(), uvIndices);
    }
  }
}
