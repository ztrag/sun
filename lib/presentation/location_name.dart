import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/text_field_dialogue.dart';
import 'package:sun/service/location_store.dart';

final kLatLongRegexp = RegExp(
  r'^(?<lat>-?(?:90(?:\.0+)?|[0-8]?\d(?:\.\d+)?)),\s*(?<lng>-?(?:180(?:\.0+)?|1[0-7]\d(?:\.\d+)?|\d?\d(?:\.\d+)?))$',
  multiLine: true,
);

class LocationName extends StatelessWidget {
  const LocationName({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ValueListenableBuilder(
        valueListenable: LocationStore().locationName,
        builder: (context, value, child) => TextFieldDialogue(
          value,
          hint: 'Coordinates (i.e. 45.5281, -122.6912)',
          onSubmitted: (text) async {
            final match = kLatLongRegexp.firstMatch(text);

            if (match != null) {
              final latitude = double.parse(match.namedGroup('lat')!);
              final longitude = double.parse(match.namedGroup('lng')!);

              LocationStore().setLatLng(latitude, longitude);
            }
          },
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
