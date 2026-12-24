import 'package:flutter/material.dart';

import 'new_list_screen.dart';

class RenameListScreen extends StatelessWidget {
  const RenameListScreen({super.key, required this.listId});
  final String listId;
  @override
  Widget build(BuildContext context) => NewListScreen(listId: listId);
}
