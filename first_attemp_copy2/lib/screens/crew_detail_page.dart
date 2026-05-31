import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/crew_cubit.dart';
import '../models/crew_member.dart';

class CrewDetailPage extends StatelessWidget {
  const CrewDetailPage({super.key, required this.member});

  final CrewMember member;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CrewCubit>();
    final isFav = cubit.isFavorite(member.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(member.name.isEmpty ? 'Crew member' : member.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Убрать из избранного' : 'В избранное',
            onPressed: () => context.read<CrewCubit>().toggleFavorite(member),
            icon: Icon(isFav ? Icons.star : Icons.star_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: member.imageUrl.isEmpty
                  ? Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Center(child: Icon(Icons.person, size: 56)),
                    )
                  : Image.network(
                      member.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, __) {
                        return Container(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Center(child: Icon(Icons.broken_image, size: 56)),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            member.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(label: 'Agency: ${member.agency.isEmpty ? '—' : member.agency}'),
              _Chip(label: 'Status: ${member.status.isEmpty ? '—' : member.status}'),
              _Chip(label: 'Launches: ${member.launchIds.length}'),
            ],
          ),
          const SizedBox(height: 16),
          if (member.wikipediaUrl.isNotEmpty) ...[
            Text(
              'Wikipedia',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            SelectableText(member.wikipediaUrl),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(label),
      ),
    );
  }
}


