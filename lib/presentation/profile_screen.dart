import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/providers/auth_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: authState.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Non connecté'));
          }
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: user.image.isNotEmpty ? NetworkImage(user.image) : null,
                  child: user.image.isEmpty ? Text(user.firstName[0]) : null,
                ),
                const SizedBox(height: 16),
                Text(user.fullName, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('@${user.username}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(user.email, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 24),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
                  onTap: () => ref.read(authControllerProvider.notifier).logout(),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Erreur : $error')),
      ),
    );
  }
}
