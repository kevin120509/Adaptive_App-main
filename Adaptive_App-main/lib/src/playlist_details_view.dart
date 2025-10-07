import 'package:flutter/material.dart';
import 'package:googleapis/youtube/v3.dart';

class PlaylistDetailsView extends StatelessWidget {
  const PlaylistDetailsView({
    required this.playlistItems,
    required this.onTap,
    super.key,
  });

  final List<PlaylistItem> playlistItems;
  final void Function(String videoId) onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: playlistItems.length,
      itemBuilder: (context, index) {
        final playlistItem = playlistItems[index];
        final snippet = playlistItem.snippet;

        if (snippet == null)
          return const SizedBox.shrink(); // Oculta si no hay datos

        final thumbnailUrl = snippet.thumbnails?.default_?.url;
        final videoId = snippet.resourceId?.videoId;

        if (videoId == null)
          return const SizedBox.shrink(); // Oculta si no hay ID de video

        return ListTile(
          leading: thumbnailUrl != null
              ? Image.network(thumbnailUrl,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.error))
              : const Icon(Icons.music_video),
          title: Text(snippet.title ?? 'Sin Título'),
          subtitle: Text(
            snippet.description ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // Al tocar, llama a la función que nos pasaron
          onTap: () => onTap(videoId),
        );
      },
    );
  }
}
