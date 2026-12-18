import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/user_controller.dart';
import '../models/app_user.dart';
import 'add_user_dialog.dart';
import '../services/location_service.dart';
import 'sort_sheet.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
      create: (_) => UserController(), child: const _HomeBody());
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  final _searchController = TextEditingController();
  final _locationService = LocationService();
  String _location = 'Getting location…';

  @override
  void initState() {
    super.initState();
    unawaited(_loadCurrentLocation());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch(UserController controller, {bool refresh = false}) {
    final hadSearch = _searchController.text.isNotEmpty;
    final hadStoredSearch = controller.clearSearch();
    _searchController.clear();
    if (refresh && (hadSearch || hadStoredSearch)) {
      unawaited(controller.refresh());
    }
  }

  Future<void> _loadCurrentLocation() async {
    try {
      final currentPlace = await _locationService.currentPlace();
      if (mounted) setState(() => _location = currentPlace);
    } catch (error) {
      debugPrint('Load current location failed: $error');
      if (!mounted) return;
      setState(() => _location = 'Location unavailable');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Allow location access and enable location services to show your location.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<UserController>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF100E09),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.location_on, size: 18),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                _location,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: context.read<AuthController>().signOut),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () {
          _clearSearch(c, refresh: true);
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AddUserDialog(controller: c),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: c.search,
                    decoration: InputDecoration(
                      hintText: 'search by name or phone',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Sort',
                  style: IconButton.styleFrom(backgroundColor: Colors.black),
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  onPressed: () => showSortSheet(
                    context,
                    c,
                    onSortChanged: () => _clearSearch(c),
                  ),
                ),
          ]),
          const SizedBox(height: 12),
          const Text('Users Lists', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Expanded(child: _list(c)),
        ]),
      ),
    );
  }

  Widget _list(UserController c) {
    final showFooter = c.loading || c.error != null;
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 200 && c.error == null) c.loadMore();
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: c.users.length + 1,
          itemBuilder: (_, i) {
            if (i == c.users.length) {
              if (c.error != null) {
                return TextButton(
                  onPressed: c.refresh,
                  child: Text('${c.error} Tap to retry'),
                );
              }
              if (!showFooter && c.users.isNotEmpty) {
                // Covers tall screens where the first page does not scroll.
                if (c.hasMore) {
                  return TextButton(onPressed: c.loadMore, child: const Text('Load more'));
                }
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                    child: c.loading
                        ? const CircularProgressIndicator()
                        : const Text('No users found. Tap + to add one.')),
              );
            }
            final u = c.users[i];
            return Card(
              color: Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.all(8),
                leading: CircleAvatar(
                  radius: 28,
                  backgroundImage: u.imageAsset != null
                      ? AssetImage(u.imageAsset!)
                      : u.image == null ? null : MemoryImage(u.image!),
                  child: u.imageAsset == null && u.image == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('Age: ${u.age}\n${u.phone}'),
                trailing: PopupMenuButton<String>(
                  tooltip: 'User actions',
                  onSelected: (action) {
                    if (action == 'delete') _confirmDelete(c, u);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(UserController controller, AppUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete user?'),
        content: Text('Delete ${user.name}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await controller.deleteUser(user);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User deleted.')));
    } catch (error) {
      debugPrint('Delete user failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete the user.')),
      );
    }
  }
}
