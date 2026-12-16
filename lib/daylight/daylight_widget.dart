import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sun/daylight/daylight_plot.dart';
import 'package:sun/service/location_store.dart';
import 'package:sun/util/hovering_item.dart';
import 'package:sun/uv/uv_index_time.dart';

class DaylightWidget extends StatelessWidget {
  final List<UvIndexTime> uvIndices;
  final HoveringItem<UvIndexTime> current;

  const DaylightWidget({
    super.key,
    required this.uvIndices,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = min(constraints.maxWidth, 800.0);
        return Center(
          child: SizedBox(
            width: width,
            height: width * 0.33,
            child: ValueListenableBuilder(
              valueListenable: LocationStore().latLng,
              builder: (_, value, _) => value == null
                  ? SizedBox.shrink()
                  : DaylightPlot(
                      uvIndices: uvIndices,
                      current: current,
                      latitude: value.x,
                      longitude: value.y,
                    ),
            ),
          ),
        );
      },
    );
  }
}
