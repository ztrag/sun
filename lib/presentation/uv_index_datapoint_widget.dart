import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/uv_index_sun_icon.dart';
import 'package:sun/presentation/uv_index_time_presentation.dart';
import 'package:sun/uv/uv_index_time.dart';

class UvIndexDatapointWidget extends StatelessWidget {
  final UvIndexTime data;

  const UvIndexDatapointWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Text(
            data.uvIndex.toStringAsFixed(1),
            style: Theme.of(context).textTheme.titleSmall!
                .copyWith(color: data.color),
            textScaler: TextScaler.linear(1),
          ),
        ),
        UvIndexSunIcon(data: data),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Text(
            '${data.dateTime.hour}:${'${data.dateTime.minute}'.padLeft(2, '0')}',
            style: Theme.of(context).textTheme.labelSmall,
            textScaler: TextScaler.linear(1),
          ),
        ),
        Text(
          data.minutesToBurnString,
          style: Theme.of(context).textTheme.labelSmall,
          textScaler: TextScaler.linear(1),
        ),
      ],
    );
  }
}
