import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/uv_index_datapoint_widget.dart';
import 'package:sun/uv/uv_index_time.dart';

class UvIndicesListView extends StatelessWidget {
  final List<UvIndexTime> data;
  final ValueNotifier<UvIndexTime?>? selected;

  const UvIndicesListView({super.key, required this.data, this.selected});

  @override
  Widget build(BuildContext context) {
    final scale = selected == null ? 0.8 : 1.0;
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: data.length,
        itemBuilder: (_, i) {
          return Transform.scale(
            scale: scale,
            child: SizedBox(
              width: 60 * scale,
              child: ListenableBuilder(
                listenable: Listenable.merge([if (selected != null) selected]),
                builder: (_, _) {
                  final child = UvIndexDatapointWidget(data: data[i]);
                  return Material(
                    borderRadius: BorderRadius.circular(6.0),
                    color: selected?.value == data[i]
                        ? Colors.grey.shade800
                        : Colors.transparent,
                    child: selected == null
                        ? child
                        : InkWell(
                            borderRadius: BorderRadius.circular(6.0),
                            onTap: () => selected!.value = data[i],
                            child: child,
                          ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
