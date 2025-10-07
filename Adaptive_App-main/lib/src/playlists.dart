import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:googleapis/youtube/v3.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';

class Playlists extends StatelessWidget {
  const Playlists({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Playlists')),
      body: Consumer<AuthedUserPlaylists>(
        builder: (context, authedUserPlaylists, child) {
          final playlists = authedUserPlaylists.playlists;
          if (playlists.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return _PlaylistsListView(items: playlists);
        },
      ),
    );
  }
}

class _PlaylistsListView extends StatelessWidget {
  const _PlaylistsListView({required this.items});

  final List<Playlist> items;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final playlist = items[index];
        final snippet = playlist.snippet;
        final title = snippet?.title ?? 'No Title';
        final thumbnailUrl = snippet?.thumbnails?.default_?.url;

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListTile(
            leading: thumbnailUrl != null
                // Using the proxy server for images
                ? Image.network(thumbnailUrl.replaceFirst('https://i.ytimg.com', 'http://localhost:8080'))
                : const Icon(Icons.image_not_supported),
            title: Text(title),
            subtitle: Text(snippet?.description ?? ''),
            onTap: () {
              if (playlist.id != null) {
                context.go(
                  Uri(
                    path: '/playlist/${playlist.id}',
                    queryParameters: <String, String>{
                      'title': title,
                    },
                  ).toString(),
                );
              }
            },
          ),
        );
      },
    );
  }
}
