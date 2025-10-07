import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'app_state.dart';

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();
  GoogleAuthClient(this._headers);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class AdaptiveLogin extends StatelessWidget {
  const AdaptiveLogin({
    required this.webClientId,
    required this.desktopClientId,
    required this.scopes,
    required this.loginButtonChild,
    super.key,
  });

  final String webClientId;
  final String desktopClientId;
  final List<String> scopes;
  final Widget loginButtonChild;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => _login(context),
          child: loginButtonChild,
        ),
      ),
    );
  }

  Future<void> _login(BuildContext context) async {
    final appState = context.read<AuthedUserPlaylists>();
    http.Client? httpClient;

    try {
      GoogleSignIn googleSignIn;
      if (kIsWeb) {
        googleSignIn = GoogleSignIn(
          scopes: scopes,
          clientId: webClientId,
        );
      } else if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
        googleSignIn = GoogleSignIn(
          scopes: scopes,
          clientId: desktopClientId,
        );
      } else {
        googleSignIn = GoogleSignIn(
          scopes: scopes,
        );
      }

      final googleSignInAccount = await googleSignIn.signIn();
      if (googleSignInAccount != null) {
        final authHeaders = await googleSignInAccount.authHeaders;
        httpClient = GoogleAuthClient(authHeaders);
      }

      if (httpClient != null) {
        appState.setAuthClient(httpClient);
        if (context.mounted) {
          GoRouter.of(context).go('/');
        }
      }
    } catch (e, st) {
      print('<<<<<<<<<<<<<<<<<< ERROR EN LOGIN >>>>>>>>>>>>>>>>>>');
      print(e);
      print(st);
      print('<<<<<<<<<<<<<<<<<<<<<<<<>>>>>>>>>>>>>>>>>>>>>>');
    }
  }
}