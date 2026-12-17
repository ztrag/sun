import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/uv_index_datapoint_widget.dart';
import 'package:sun/uv/uv_index_time.dart';

class UvIndicesListView extends StatelessWidget {
  final List<UvIndexTime> data;
  final ValueNotifier<UvIndexTime?>? selected;

  const UvIndicesListView({super.key, required this.data, this.selected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: CustomScrollView(
        scrollDirection: Axis.horizontal,
        slivers: [
          ..._groups(context).map(
            (group) => SliverMainAxisGroup(
              slivers: [
                PinnedHeaderSliver(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: group.first,
                  ),
                ),
                SliverList.builder(
                  itemCount: group.length - 1,
                  itemBuilder: (_, i) => group[i + 1],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<List<Widget>> _groups(BuildContext context) {
    final scale = selected == null ? 0.8 : 1.0;
    final list = <List<Widget>>[];
    var date = DateTime(0);
    var current = <Widget>[];
    final today = DateUtils.dateOnly(DateTime.now());

    for (final e in data) {
      final eDate = DateUtils.dateOnly(e.dateTime);
      if (eDate != date) {
        date = eDate;
        current = [
          date == today
              ? SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(DateFormat.MMM().format(date)),
                      Text(
                        '${date.day}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
        ];
        list.add(current);
      }

      current.add(
        Transform.scale(
          scale: scale,
          child: SizedBox(
            width: 60 * scale,
            child: ListenableBuilder(
              listenable: Listenable.merge([if (selected != null) selected]),
              builder: (_, _) {
                final child = UvIndexDatapointWidget(data: e);
                return Material(
                  borderRadius: BorderRadius.circular(6.0),
                  color: selected?.value == e
                      ? Colors.grey.shade900
                      : Colors.transparent,
                  child: selected == null
                      ? child
                      : InkWell(
                          borderRadius: BorderRadius.circular(6.0),
                          onTap: () =>
                              selected!.value = selected!.value == e ? null : e,
                          child: child,
                        ),
                );
              },
            ),
          ),
        ),
      );
    }

    return list;
  }
}
