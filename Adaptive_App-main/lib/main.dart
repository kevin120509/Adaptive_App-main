import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'src/adaptive_login.dart';
import 'src/adaptive_playlists.dart';
import 'src/app_state.dart';
import 'src/playlist_details.dart';

final scopes = ['https://www.googleapis.com/auth/youtube.readonly'];

// TODO: Replace with your actual client IDs
const String webClientId = '540144537264-0bqitf5bb7dsa6mqmpk9gkt010j8tmia.apps.googleusercontent.com';
const String desktopClientId = '540144537264-dfqiofq72kf7gjao8ub4icu5jscr0k38.apps.googleusercontent.com';

final _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
        path: '/',
        builder: (context, state) => const AdaptivePlaylists(),
        redirect: (context, state) {
          if (!context.read<AuthedUserPlaylists>().isLoggedIn) {
            return '/login';
          }
          return null;
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'login',
            builder: (context, state) {
              return AdaptiveLogin(
                webClientId: webClientId,
                desktopClientId: desktopClientId,
                scopes: scopes,
                loginButtonChild: const Text('Login to YouTube'),
              );
            },
          ),
          GoRoute(
            path: 'playlist/:id',
            builder: (context, state) {
              final title = state.uri.queryParameters['title']!;
              final id = state.pathParameters['id']!;
              return Scaffold(
                appBar: AppBar(title: Text(title)),
                body: PlaylistDetails(playlistId: id, playlistName: title),
              );
            },
          ),
        ]),
  ],
);

void main() {
  runApp(
    ChangeNotifierProvider<AuthedUserPlaylists>(
      create: (context) => AuthedUserPlaylists(),
      child: const PlaylistsApp(),
    ),
  );
}

class PlaylistsApp extends StatelessWidget {
  const PlaylistsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Your Playlists',
      theme: FlexColorScheme.light(scheme: FlexScheme.red).toTheme,
      darkTheme: FlexColorScheme.dark(scheme: FlexScheme.red).toTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
