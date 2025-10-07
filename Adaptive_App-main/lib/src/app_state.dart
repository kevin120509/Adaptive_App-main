import 'package:flutter/foundation.dart';
import 'package:googleapis/youtube/v3.dart';
import 'package:http/http.dart' as http;

class AuthedUserPlaylists extends ChangeNotifier {
  http.Client? _client;
  bool get isLoggedIn => _client != null;

  List<Playlist> _playlists = [];
  List<Playlist> get playlists => _playlists;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void setAuthClient(http.Client? client) {
    _client = client;
    if (_client != null) {
      _fetchPlaylists();
    }
    notifyListeners();
  }

  Future<void> retryFetchPlaylists() async {
    await _fetchPlaylists();
  }

  Future<void> _fetchPlaylists() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final youtubeApi = YouTubeApi(_client!);
      final playlistListResponse = await youtubeApi.playlists.list(
        ['snippet', 'contentDetails'],
        mine: true,
        maxResults: 50,
      );

      _playlists = playlistListResponse.items ?? [];
    } catch (e) {
      print('Error fetching playlists: $e');
      _error = 'Failed to fetch playlists. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<PlaylistItem>> getPlaylistItems(String playlistId) async {
    try {
      final youtubeApi = YouTubeApi(_client!);
      final playlistItemsListResponse = await youtubeApi.playlistItems.list(
        ['snippet', 'contentDetails'],
        playlistId: playlistId,
        maxResults: 50,
      );

      return playlistItemsListResponse.items ?? [];
    } catch (e) {
      print('Error fetching playlist items: $e');
      return [];
    }
  }
}