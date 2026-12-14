import 'package:sun/ascii/ansi_stdout.dart';
import 'package:sun/sun_build_tool/sun_build_tool.dart';
import 'package:sun/sun_icon/sun_icon.dart';

const _help = '''
A tool for developing sun

Available commands:

 help [-h]    --  Print help.
 build-tool  ---  Build sun tool.
 icon   -- -- --  Create app icons.
 

Usage: sun <command> [arguments]
''';

void main(List<String> args) async {
  if (args.isEmpty) {
    _sunHelp();
    return;
  }

  _runSunCommand(args);
}

void _runSunCommand(List<String> args) {
  final command = args.first;
  final commandArgs = args.sublist(1);

  switch (command) {
    case '-h':
      _sunHelp();
      return;
    case 'build-tool':
      sunBuildTool();
      return;
    case 'icon':
      sunIcon(commandArgs);
      return;
    default:
      writeln('Unknown command [$command]\n', TextStyle.error);
      _sunHelp();
      return;
  }
}

void _sunHelp() {
  writeln(_help, TextStyle.help);
}
