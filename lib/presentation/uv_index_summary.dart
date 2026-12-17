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
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                data.uvIndex.toStringAsFixed(1),
                style: Theme.of(context).textTheme.labelLarge!
                    .copyWith(color: data.color, fontSize: 40),
                textScaler: TextScaler.linear(1),
                textHeightBehavior: TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top:2, bottom:2, right: 16.0),
              child: Column(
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
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom:2,right: 16.0),
              child: Column(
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
            ),
          ],
        ),
      ],
    );
  }
}
