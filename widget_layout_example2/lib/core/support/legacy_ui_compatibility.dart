// ignore_for_file: deprecated_member_use

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

export 'package:flutter/material.dart'
    show InputDecoration, OutlineInputBorder, Theme, ThemeExtension;

class LegacyMaterialSurface extends StatelessWidget {
  const LegacyMaterialSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return legacy.Material(
      type: legacy.MaterialType.transparency,
      child: child,
    );
  }
}

class LegacyUiCompatibility extends StatelessWidget {
  const LegacyUiCompatibility({
    super.key,
    this.extensions = const [],
    required this.child,
  });

  final Iterable<legacy.ThemeExtension<dynamic>> extensions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialUiCompatibilityBridge(
      child: CupertinoUiCompatibilityBridge(
        child: Builder(
          builder: (BuildContext context) {
            return legacy.Theme(
              data: legacy.Theme.of(context).copyWith(extensions: extensions),
              child: child,
            );
          },
        ),
      ),
    );
  }
}
