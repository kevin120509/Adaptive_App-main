import 'package:flutter/material.dart';
import 'package:googleapis/youtube/v3.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_state.dart';
import 'playlist_details_view.dart';

class PlaylistDetails extends StatefulWidget {
  const PlaylistDetails({
    required this.playlistId,
    required this.playlistName,
    super.key,
  });

  final String playlistId;
  final String playlistName;

  @override
  State<PlaylistDetails> createState() => _PlaylistDetailsState();
}

class _PlaylistDetailsState extends State<PlaylistDetails> {
  late Future<List<PlaylistItem>> _playlistItemsFuture;

  @override
  void initState() {
    super.initState();
    // Cargamos la lista de videos al iniciar
    _playlistItemsFuture = _getPlaylistItems();
  }

  // Si la playlist cambia (en modo de pantalla ancha), recargamos la lista
  @override
  void didUpdateWidget(PlaylistDetails oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playlistId != oldWidget.playlistId) {
      _playlistItemsFuture = _getPlaylistItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PlaylistItem>>(
      future: _playlistItemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No hay videos en esta playlist.'));
        }

        final playlistItems = snapshot.data!;

        // Simplemente pasamos los datos a la vista y definimos qué hacer al tocar
        return PlaylistDetailsView(
          playlistItems: playlistItems,
          onTap: (videoId) async {
            // La lógica original: abrir la URL
            final url = Uri.parse('https://www.youtube.com/watch?v=$videoId');
            if (await canLaunchUrl(url)) {
              await launchUrl(url);
            }
          },
        );
      },
    );
  }

  Future<List<PlaylistItem>> _getPlaylistItems() {
    return context
        .read<AuthedUserPlaylists>()
        .getPlaylistItems(widget.playlistId);
  }
}
