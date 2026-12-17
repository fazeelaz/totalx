import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/user_controller.dart';
import 'add_user_dialog.dart';
import 'sort_sheet.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
      create: (_) => UserController(), child: const _HomeBody());
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<UserController>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF100E09),
        foregroundColor: Colors.white,
        title: const Row(children: [
          Icon(Icons.location_on, size: 18),
          Text(' Nilambur', style: TextStyle(fontSize: 15)),
        ]),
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
        onPressed: () => showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AddUserDialog(controller: c)),
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
                Expanded(
                  child: TextField(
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
                  onPressed: () => showSortSheet(context, c),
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
                return TextButton(onPressed: c.loadMore, child: Text('${c.error} Tap to retry'));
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
              ),
            );
          },
        ),
      ),
    );
  }
}
