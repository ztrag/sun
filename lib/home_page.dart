import 'package:material_ui/material_ui.dart';
import 'package:sun/presentation/location_name.dart';
import 'package:sun/presentation/uv_indices_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [LocationName(), Expanded(child: UvIndicesWidget())],
          ),
        ),
      ),
    );
  }
}
