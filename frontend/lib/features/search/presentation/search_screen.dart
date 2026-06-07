import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../provider/search_provider.dart';

@RoutePage()
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(searchUsersProvider(_query));
    final showUserResults = _query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: StytchColors.scaffold,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search people',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 18),
            if (showUserResults) ...[
              Text(
                'Results',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: StytchColors.textBright,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              LoadingOrError(
                value: users,
                data: () {
                  final results = users.requireValue;
                  if (results.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No users found yet.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: StytchColors.textDim),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final user in results) ...[
                        _SearchUserTile(user: user),
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
            ],
            Text(
              'Discover',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: StytchColors.textBright,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Posts from people across STYTCH.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
            ),
            const SizedBox(height: 14),
            const _MockDiscoverGrid(),
          ],
        ),
      ),
    );
  }
}

class _MockDiscoverGrid extends StatelessWidget {
  const _MockDiscoverGrid();

  @override
  Widget build(BuildContext context) {
    const tileCount = 18;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tileCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: StytchColors.panelElevated,
            border: Border.all(color: StytchColors.borderFaint),
          ),
          child: Center(
            child: Icon(
              Icons.image_outlined,
              color: StytchColors.textFaint,
              size: 26,
            ),
          ),
        );
      },
    );
  }
}

class _SearchUserTile extends StatelessWidget {
  const _SearchUserTile({required this.user});

  final dynamic user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: StytchColors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.zero,
        border: Border.all(color: StytchColors.borderFaint),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: StytchColors.borderLight),
              image: user.avatarUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(user.avatarUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: user.avatarUrl.isEmpty
                ? const Icon(Icons.person_outline_rounded)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName.isNotEmpty
                      ? user.displayName
                      : user.username,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: StytchColors.textBright,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '@${user.username}${user.pronouns.isNotEmpty ? '  •  ${user.pronouns}' : ''}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
                ),
                if (user.bio.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    user.bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: StytchColors.textLight,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
