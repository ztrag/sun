import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sun/daylight/daylight_details.dart';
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
          child: ListenableBuilder(
            listenable: LocationStore().latLng,
            builder: (_, _) {
              final latLng = LocationStore().latLng.value;
              return latLng == null
                  ? SizedBox.shrink()
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5.0),
                          child: SizedBox(
                            width: width,
                            height: 200,
                            child: DaylightDetails(
                              current: current,
                              latitude: latLng.x,
                              longitude: latLng.y,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5.0),
                          child: SizedBox(
                            width: width,
                            height: width * 0.5,
                            child: DaylightPlot(
                              uvIndices: uvIndices,
                              current: current,
                              latitude: latLng.x,
                              longitude: latLng.y,
                            ),
                          ),
                        ),
                      ],
                    );
            },
          ),
        );
      },
    );
  }
}
