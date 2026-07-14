import 'dart:io';

import 'package:shelf/shelf_io.dart' as io;

import 'package:shelf/shelf.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:task_api/routes.dart';

void main() async {
  final taskRoutes = TaskRoutes();

  final address = InternetAddress.anyIPv4;

  final port = 8080;

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsHeaders())
      .addHandler(taskRoutes.router.call);

  final server = await io.serve(handler, address, port);

  print('🚀 Server running at http://localhost:${server.port}');
  print('📱 Ready for Flutter connection!');
}
