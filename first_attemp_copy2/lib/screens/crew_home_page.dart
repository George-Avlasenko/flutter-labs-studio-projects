import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/crew_cubit.dart';
import '../bloc/crew_state.dart';
import '../models/crew_member.dart';
import 'crew_detail_page.dart';

class CrewHomePage extends StatelessWidget {
  const CrewHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('SpaceX Crew'),
          actions: [
            IconButton(
              tooltip: 'Обновить',
              onPressed: () => context.read<CrewCubit>().fetch(),
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Список'),
              Tab(text: 'Избранное'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CrewListTab(),
            _FavoritesTab(),
          ],
        ),
      ),
    );
  }
}

class _CrewListTab extends StatelessWidget {
  const _CrewListTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CrewCubit, CrewState>(
      builder: (context, state) {
        if (state.status == CrewLoadStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == CrewLoadStatus.failure) {
          return _ErrorView(
            message: state.errorMessage ?? 'Ошибка',
            showFavoritesButton: state.isOffline && state.hasCachedFavorites,
          );
        }

        // success / initial with cached
        final crew = state.crew;
        if (crew.isEmpty) {
          return _ErrorView(
            message: 'Список пуст. Попробуйте обновить.',
            showFavoritesButton: state.hasCachedFavorites,
          );
        }

        return RefreshIndicator(
          onRefresh: () => context.read<CrewCubit>().fetch(),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8),
            itemCount: crew.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _Banner(
                  isOffline: state.isOffline,
                );
              }
              final m = crew[index - 1];
              return _CrewTile(member: m);
            },
          ),
        );
      },
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CrewCubit, CrewState>(
      builder: (context, state) {
        final favCrew = state.favorites;
        if (favCrew.isEmpty) {
          return const Center(child: Text('Пока нет избранных элементов.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8),
          itemCount: favCrew.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _Banner(
                isOffline: state.isOffline,
              );
            }
            final m = favCrew[index - 1];
            return _CrewTile(member: m);
          },
        );
      },
    );
  }
}

class _CrewTile extends StatelessWidget {
  const _CrewTile({required this.member});

  final CrewMember member;

  @override
  Widget build(BuildContext context) {
    final isFav = context.select<CrewCubit, bool>((c) => c.isFavorite(member.id));

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        backgroundImage: member.imageUrl.isEmpty ? null : NetworkImage(member.imageUrl),
        child: member.imageUrl.isEmpty ? const Icon(Icons.person) : null,
      ),
      title: Text(member.name),
      subtitle: Text('${member.agency.isEmpty ? '—' : member.agency} • '
          '${member.status.isEmpty ? '—' : member.status}'),
      trailing: IconButton(
        tooltip: isFav ? 'Убрать из избранного' : 'В избранное',
        onPressed: () => context.read<CrewCubit>().toggleFavorite(member),
        icon: Icon(isFav ? Icons.star : Icons.star_border),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CrewDetailPage(member: member),
          ),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.isOffline});

  final bool isOffline;
  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.wifi_off),
              const SizedBox(width: 12),
              const Expanded(child: Text('Офлайн: сервис недоступен')),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.showFavoritesButton,
  });

  final String message;
  final bool showFavoritesButton;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<CrewCubit>().retry(),
              child: const Text('Повторить запрос'),
            ),
            if (showFavoritesButton) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => DefaultTabController.of(context).animateTo(1),
                child: const Text('Перейти в избранное (кеш)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}


