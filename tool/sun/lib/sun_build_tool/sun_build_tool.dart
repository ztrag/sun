import 'package:sun/ascii/ansi_stdout.dart';
import 'package:sun/process.dart';

Future<void> sunBuildTool() async {
  writeln('Building sun...', TextStyle.highlighted);
  await runProcess(
    'dart',
    ['pub', 'global', 'activate', '--source', 'path', './tool/sun'],
  );
}
