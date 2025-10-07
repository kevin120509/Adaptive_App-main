import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart'; // IMPORTACIÓN CORREGIDA
import 'package:shelf_router/shelf_router.dart';

final _router = Router()
  ..get('/<videoId>/<apiKey>', (
    Request req,
    String videoId,
    String apiKey,
  ) async {
    final videoUrl =
        'https://www.googleapis.com/youtube/v3/videos?part=snippet&id=$videoId&key=$apiKey';
    final videoResponse = await http.get(Uri.parse(videoUrl));
    return Response.ok(
      videoResponse.body,
      headers: {'Content-Type': 'application/json'},
    );
  });

void main(List<String> args) async {
  final ip = InternetAddress.anyIPv4;

  // CORRECCIÓN AQUÍ:
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsHeaders()) // Middleware corregido
      .addHandler(_router);

  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await serve(handler, ip, port);
  print('Server listening on port ${server.port}');
}
