import 'package:flutter/material.dart';

class ExpandableSettingsSection extends StatefulWidget {
  const ExpandableSettingsSection({
    super.key,
    required this.label,
    required this.children,
  });
  final String label;
  final List<Widget> children;
  @override
  State<ExpandableSettingsSection> createState() =>
      _ExpandableSettingsSectionState();
}

class _ExpandableSettingsSectionState extends State<ExpandableSettingsSection> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Divider(thickness: 1, color: Colors.grey[300]!),
      InkWell(
        onTap: () => setState(() => expanded = !expanded),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            IconButton(
              tooltip:
                  '${expanded ? 'Collapse' : 'Expand'} ${widget.label.toLowerCase()}',
              onPressed: () => setState(() => expanded = !expanded),
              icon: Icon(
                expanded ? Icons.remove : Icons.add,
                size: 20,
                color: Colors.blue[700]!,
              ),
            ),
          ],
        ),
      ),
      if (expanded)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Align(
            alignment: Alignment.centerRight,
            child: Wrap(spacing: 8, runSpacing: 8, children: widget.children),
          ),
        ),
    ],
  );
}
