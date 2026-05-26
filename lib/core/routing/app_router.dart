import 'package:go_router/go_router.dart';
import '../../features/feed/presentation/pages/feed_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const FeedPage(),
    ),
  ],
);
