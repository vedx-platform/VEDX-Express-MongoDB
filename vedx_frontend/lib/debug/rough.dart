import 'package:flutter/material.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';

class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          AppAppBar(
            title: 'Academic Period',
            subtitle: 'Manage your academic year and related settings.',
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.more_vert_rounded),
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ],
            illustration: Icon(
              Icons.school_rounded,
              size: 70,
              color: Colors.white.withValues(alpha: 0.24),
            ),
          ),

          SliverList.builder(
            itemCount: 30,
            itemBuilder: (_, index) {
              return ListTile(title: Text('Item ${index + 1}'));
            },
          ),
        ],
      ),
    );
  }
}
