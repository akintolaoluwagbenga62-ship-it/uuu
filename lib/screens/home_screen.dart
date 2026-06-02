import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../auth_state.dart';
import '../theme.dart';
import '../widgets/bondly_logo.dart';
import '../widgets/widgets.dart';
import '../widgets/post_card.dart';
import 'ai_hub_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _moods = ['all', 'hype', 'chill', 'deep', 'funny'];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final auth = context.watch<AuthState>();
    final posts = app.filteredPosts;

    return Scaffold(
      backgroundColor: BColor.bg,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (ctx, _) => [
            SliverToBoxAdapter(child: Column(children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(children: [
                  const BondlyLogo(size: 32, showText: true),
                  const Spacer(),
                  _IconBtn(icon: Icons.ondemand_video_outlined, onTap: () {}),
                  const SizedBox(width: 8),
                  _IconBtn(
                    icon: Icons.ghost_outlined.codePoint != -1 ? Icons.remove_red_eye_outlined : Icons.remove_red_eye_outlined,
                    onTap: app.toggleGhost,
                    active: app.ghostMode,
                    customWidget: Text('👻', style: TextStyle(fontSize: app.ghostMode ? 18 : 16)),
                  ),
                  const SizedBox(width: 8),
                  _IconBtn(icon: Icons.psychology_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiHubScreen()))),
                ]),
              ),

              // Ghost banner
              GhostModeBanner(ghostMode: app.ghostMode, timeLeft: app.ghostTimeLeft, onTap: app.toggleGhost),

              // Stories
              StoryBar(users: app.seedUsers),
              const BDivider(),

              // Mood filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(children: _moods.map((m) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: MoodChip(mood: m, selected: app.moodFilter == m, onTap: () => app.setMood(m)),
                )).toList()),
              ),
              const BDivider(),
            ])),
          ],
          body: !app.postsLoaded
              ? const Center(child: CircularProgressIndicator(color: BColor.muted))
              : posts.isEmpty
                  ? const BEmptyState(icon: '🌬️', title: 'No posts yet', subtitle: 'Be the first to post something real.')
                  : ListView.builder(
                      itemCount: posts.length,
                      itemBuilder: (ctx, i) => PostCard(post: posts[i]),
                    ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Widget? customWidget;
  const _IconBtn({required this.icon, required this.onTap, this.active = false, this.customWidget});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: active ? BColor.text.withOpacity(0.1) : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: active ? BColor.text : BColor.border),
      ),
      child: Center(child: customWidget ?? Icon(icon, size: 18, color: active ? BColor.text : BColor.muted)),
    ),
  );
}
