import 'package:flutter/material.dart';
import '../controllers/user_controller.dart';
import '../services/user_service.dart';

void showSortSheet(
  BuildContext context,
  UserController c, {
  required VoidCallback onSortChanged,
}) {
  const labels = {
    AgeFilter.all: 'All',
    AgeFilter.older: 'Age: Older (60 and above)',
    AgeFilter.younger: 'Age: Younger (below 60)',
  };
  showModalBottomSheet(
    context: context,
    builder: (sheet) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const ListTile(title: Text('Sort', style: TextStyle(fontWeight: FontWeight.bold))),
        for (final e in labels.entries)
          ListTile(
            leading: Icon(
                c.filter == e.key ? Icons.radio_button_checked : Icons.radio_button_off,
                color: const Color(0xFF1782FF)),
            title: Text(e.value),
            onTap: () {
              if (c.filter != e.key) onSortChanged();
              c.setFilter(e.key);
              Navigator.pop(sheet);
            },
          ),
      ]),
    ),
  );
}
