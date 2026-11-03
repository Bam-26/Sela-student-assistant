import 'package:flutter/widgets.dart';

/// Takes [child] out of the layout (keeping its state) while the on-screen
/// keyboard is open. Reads the view directly: inside a Scaffold body,
/// `MediaQuery.viewInsets` has the keyboard removed already.
class HideWithKeyboard extends StatefulWidget {
  const HideWithKeyboard({super.key, required this.child});

  final Widget child;

  @override
  State<HideWithKeyboard> createState() => _HideWithKeyboardState();
}

class _HideWithKeyboardState extends State<HideWithKeyboard>
    with WidgetsBindingObserver {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _open = View.of(context).viewInsets.bottom > 0;
  }

  @override
  void didChangeMetrics() {
    final open = View.of(context).viewInsets.bottom > 0;
    if (open != _open) setState(() => _open = open);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Offstage(offstage: _open, child: widget.child);
}
