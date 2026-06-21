import 'package:flutter/material.dart';

import '../../../helper/custom/app_dialog.dart';
import '../../../helper/lang/dictionary_map.dart';

class SaveCredentialsDialog extends StatelessWidget {
  const SaveCredentialsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: Icons.save_outlined,
      title: 'Save credentials title'.lang,
      message: 'Save credentials message'.lang,
      secondaryText: 'Dont save'.lang,
      onSecondary: () => Navigator.of(context).pop(false),
      primaryText: 'Save'.lang,
      onPrimary: () => Navigator.of(context).pop(true),
    );
  }
}
