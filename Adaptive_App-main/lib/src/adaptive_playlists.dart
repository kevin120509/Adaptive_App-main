import 'package:flutter/material.dart';
import 'package:flutter_adaptive_scaffold/flutter_adaptive_scaffold.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'playlist_details.dart';

class AdaptivePlaylists extends StatefulWidget {
  const AdaptivePlaylists({super.key});

  @override
  State<AdaptivePlaylists> createState() => _AdaptivePlaylistsState();
}

class _AdaptivePlaylistsState extends State<AdaptivePlaylists> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AuthedUserPlaylists>();
    final playlists = appState.playlists;
    final isLoading = appState.isLoading;
    final error = appState.error;

    // A small screen is a phone device.
    final isSmallScreen = Breakpoints.small.isActive(context);

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(error),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                appState.retryFetchPlaylists();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (playlists.isEmpty) {
      return Center(
          child: Text(
        'No se encontraron listas de reproducción en tu cuenta de YouTube. ¡Crea una en YouTube y vuelve a intentarlo!',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.red),
      ));
    }
    if (playlists.length == 1) {
      final singlePlaylist = playlists.first;
      return Scaffold(
        appBar: AppBar(
          title: Text(singlePlaylist.snippet!.title!),
        ),
        body: PlaylistDetails(
          playlistId: singlePlaylist.id!,
          playlistName: singlePlaylist.snippet!.title!,
        ),
      );
    }
    return AdaptiveScaffold(
      selectedIndex: _selectedIndex,
      onSelectedIndexChange: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      body: (_) => PlaylistDetails(
        playlistId: playlists[_selectedIndex].id!,
        playlistName: playlists[_selectedIndex].snippet!.title!,
      ),
      smallBody: (_) => ListView.builder(
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(
                playlists[index].snippet!.thumbnails!.default_!.url!,
              ),
            ),
            title: Text(playlists[index].snippet!.title!),
            onTap: () {
              GoRouter.of(context).go(
                '/playlist/${playlists[index].id}?title=${playlists[index].snippet!.title}',
              );
            },
          );
        },
      ),
      // A medium screen is a tablet device.
      destinations: playlists
          .map(
            (p) => NavigationDestination(
              icon: const Icon(Icons.playlist_play),
              label: p.snippet!.title!,
            ),
          )
          .toList(),
    );
  }
}
