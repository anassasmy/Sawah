import 'package:flutter/material.dart';

/// Temporary screen for routes that are built in a later stage.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          'This screen is coming in the next stage.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
