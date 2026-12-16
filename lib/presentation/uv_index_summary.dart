import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/uv_index_time_presentation.dart';
import 'package:sun/uv/uv_index_time.dart';

class UvIndexSummary extends StatelessWidget {
  final UvIndexTime data;

  const UvIndexSummary({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('UV Index'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data.uvIndex.toStringAsFixed(1),
              style: Theme.of(context).textTheme.labelLarge!
                  .copyWith(color: data.color, fontSize: 40),
              textScaler: TextScaler.linear(1),
            ),
            SizedBox(width: 20),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Risk:',
                  style: Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: Colors.grey),
                ),
                Text(data.risk),
              ],
            ),
            SizedBox(width: 20),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time:',
                  style: Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: Colors.grey),
                ),
                Text(DateFormat.Hm().format(data.dateTime)),
              ],
            ),
            SizedBox(width: 20),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Max exposure:',
                  style: Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: Colors.grey),
                ),
                Text(data.minutesToBurnString),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
