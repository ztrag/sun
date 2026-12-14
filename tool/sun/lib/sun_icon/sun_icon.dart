import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:sun/ascii/ansi_stdout.dart';
import 'package:sun/process.dart';

const _help = '''
A tool for creating app icons.

1. Provided image is added rounded corners.
2. All macos images are created in place.
3. All android images are created in place.

Available arguments:

 -h               Prints help.

Usage: 

  sun icon icon/app_icon_1024.png icon/app_icon_macos_1024.png
''';

const _kMacosOut = 'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon';
const _kAndroidOut = 'android/app/src/main/res/mipmap-';

Future<void> sunIcon(List<String> args) async {
  if (args.length != 2 || args.first == '-h') {
    writeln(_help, TextStyle.help);
    return;
  }
  writeln('Creating icons...', TextStyle.highlighted);

  final macosResult = await _createMacosImages(args[1]);
  if (macosResult != 0) {
    return;
  }

  final androidResult = await _createAndroidImages(args.first);
  if (androidResult != 0) {
    return;
  }

  writeln(
    '\nDone, run the following to clear your cache.\n',
    TextStyle.highlighted,
  );
  writeln(
    'sudo rm -rfv /Library/Caches/com.apple.iconservices.store;'
    ' sudo find /private/var/folders/ \\( -name com.apple.dock.iconcache'
    ' -or -name com.apple.iconservices \\) -exec rm -rfv {} \\; ;'
    ' sleep 3;sudo touch /Applications/* ; killall Dock; killall Finder\n',
    TextStyle.highlighted,
  );
}

Future<int> _createMacosImages(String path) async {
  final tempDir = Directory.systemTemp;
  final paddedSize = 1240;

  var paddedPath = '${tempDir.path}/padded_$paddedSize.png';
  final padded = await _createPaddedImage(path, paddedPath, paddedSize);
  if (padded != 0) {
    return padded;
  }

  for (var size = 16; size <= 1024; size *= 2) {
    final result = await _createResizedImage(
      paddedPath,
      '${_kMacosOut}_$size.png',
      size,
    );
    if (result != 0) {
      return result;
    }
  }
  return 0;
}

Future<int> _createAndroidImages(String path) async {
  final tempDir = Directory.systemTemp;

  final croppedPath = '${tempDir.path}/cropped.png';
  final cropped = await _createCroppedImage(path, croppedPath, 900);
  if (cropped != 0) {
    return cropped;
  }

  final resizedPath = '${tempDir.path}/resized.png';
  final resized = await _createResizedImage(path, resizedPath, 690);
  if (resized != 0) {
    return resized;
  }

  final roundedCornersPath = '${tempDir.path}/rounded.png';
  final roundedCorners = await _createRoundedCornersImage(
    resizedPath,
    roundedCornersPath,
    140,
    130,
    21,
  );
  if (roundedCorners != 0) {
    return roundedCorners;
  }

  final paddedRoundedCornersPath = '${tempDir.path}_960.png';
  final paddedRoundedCorners = await _createPaddedImage(
    roundedCornersPath,
    paddedRoundedCornersPath,
    960,
  );
  if (paddedRoundedCorners != 0) {
    return paddedRoundedCorners;
  }

  return _createAndroidImageSet(paddedRoundedCornersPath, 'ic_launcher.png');
}

Future<int> _createAndroidImageSet(String path, String name) async {
  final androidSizeMap = {
    48: 'mdpi',
    72: 'hdpi',
    96: 'xhdpi',
    144: 'xxhdpi',
    192: 'xxxhdpi',
  };
  for (final entry in androidSizeMap.entries) {
    final result = await _createResizedImage(
      path,
      '$_kAndroidOut${entry.value}/$name',
      entry.key,
    );
    if (result != 0) {
      return result;
    }
  }
  return 0;
}

Future<int> _createRoundedCornersImage(
  String input,
  String output,
  int borderRadius1,
  int borderRadius2,
  int width,
) async {
  final size = await _getImageSize(input);
  final maskPath = '${Directory.systemTemp.path}/mask.png';
  final mask = await runProcess('magick', [
    '-size',
    '${size.x}x${size.y}',
    'xc:none',
    '-draw',
    "roundrectangle 0,0,${size.x},${size.y},$borderRadius1,$borderRadius1",
    maskPath,
  ], ProcessStartMode.inheritStdio);
  if (mask != 0) {
    return mask;
  }

  return runProcess('magick', [
    input,
    '-matte',
    maskPath,
    '-compose',
    'DstIn',
    '-composite',
    '-fill',
    'transparent',
    '-draw',
    "roundrectangle ${width ~/ 2},${width ~/ 2}"
        " ${size.x - width ~/ 2},${size.x - width ~/ 2}"
        " $borderRadius2,$borderRadius2",
    output,
  ]);
}

Future<int> _createPaddedImage(
  String input,
  String output, [
  int outSize = 1024,
]) {
  return runProcess('magick', [
    input,
    '-background',
    'none',
    '-gravity',
    'center',
    '-extent',
    '${outSize}x$outSize',
    output,
  ]);
}

Future<int> _createCroppedImage(String input, String output, int size) {
  return runProcess('magick', [
    input,
    '-gravity',
    'center',
    '-crop',
    '${size}x$size+0+0',
    '+repage',
    output,
  ]);
}

Future<int> _createResizedImage(
  String input,
  String output,
  int size, [
  bool isSvg = false,
]) {
  return runProcess('magick', [
    if (isSvg) ...['-background', 'none', '-density', '300'],
    input,
    '-resize',
    '${size}x$size',
    output,
  ]);
}

Future<Point<int>> _getImageSize(String path) async {
  final sizeRegex = RegExp(r'(\d+)x(\d+)');
  final identify = await startProcess('identify', [path]);
  Point<int>? size;
  identify.stdout.listen((event) {
    if (size != null) {
      return;
    }

    final split = utf8.decoder.convert(event).split(' ');
    for (final element in split) {
      final matches = sizeRegex.allMatches(element);
      if (matches.isNotEmpty) {
        size = Point(
          int.parse(matches.first.group(1)!),
          int.parse(matches.first.group(2)!),
        );
      }
    }
  });
  await identify.exitCode;
  return size!;
}
