import 'package:material_ui/material_ui.dart';

class TextFieldDialogue extends StatefulWidget {
  final String text;
  final String hint;
  final TextStyle? style;
  final ValueChanged<String> onSubmitted;

  const TextFieldDialogue(
    this.text, {
    super.key,
    required this.hint,
    required this.onSubmitted,
    this.style,
  });

  @override
  State<TextFieldDialogue> createState() => _TextFieldDialogueState();
}

class _TextFieldDialogueState extends State<TextFieldDialogue> {
  final GlobalKey key = GlobalKey();
  bool isDialogueOpen = false;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: key,
      onPressed: () {
        setState(() => isDialogueOpen = true);
        openTextFieldOverText().then((_) {
          if (mounted) {
            setState(() => isDialogueOpen = false);
          }
        });
      },
      child: isDialogueOpen
          ? SizedBox.shrink()
          : Text(widget.text, style: widget.style),
    );
  }

  Future<void> openTextFieldOverText() async {
    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final offset = renderBox.localToGlobal(Offset.zero);
    final maxWidth = MediaQuery.of(context).size.width - offset.dx - 8;

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      pageBuilder: (context, anim1, anim2) =>
          _TextField(offset: offset, maxWidth: maxWidth, parent: widget),
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(opacity: anim1, child: child);
      },
    );
  }
}

class _TextField extends StatefulWidget {
  final Offset offset;
  final double maxWidth;
  final TextFieldDialogue parent;

  const _TextField({
    required this.offset,
    required this.maxWidth,
    required this.parent,
  });

  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  final TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.0),
            Text(widget.parent.hint),
            TextField(
              textAlign: TextAlign.center,
              autofocus: true,
              controller: controller,
              style: widget.parent.style,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  vertical: 8.0,
                  horizontal: 4.0,
                ),
                border: InputBorder.none,
              ),
              onSubmitted: (t) {
                widget.parent.onSubmitted(t);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
