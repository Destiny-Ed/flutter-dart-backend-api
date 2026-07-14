import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class TaskRoutes {
  final List<Map<String, dynamic>> _tasks = [];

  final _header = {'Content-Type': 'application/json'};

  //{"title": "Learn Shelf", "completed": false, 'description' : "kdfkdf"}

  Router get router {
    final router = Router();

    //GET /tasks
    router.get('/tasks', (Request request) {
      return Response.ok(
        jsonEncode({'tasks': _tasks, 'message': "Tasks fetched successfully"}),
        headers: _header,
      );
    });

    // POST /tasks
    router.post('/tasks', (Request request) async {
      final body = await request.readAsString();
      final Map<String, dynamic> data = jsonDecode(body);

      final title = data['title'] as String?;
      final description = data['description'] as String?;
      final completed = data['completed'] as bool?;

      if (title == null || description == null) {
        return Response.badRequest(body: jsonEncode({"Message": "title or description is required"}));
      }

      final id = DateTime.now().millisecondsSinceEpoch;
      _tasks.add({'id': id, "title": title, "completed": completed ?? false, 'description': description});

      return Response.ok(jsonEncode(data), headers: _header);
    });

    // DELETE /tasks/<id>
    router.delete('/tasks/<id>', (Request request) {
      final id = request.params['id'];

      if (id == null) {
        return Response.badRequest(body: jsonEncode({"Message": "ID is required"}));
      }

      final taskIndex = _tasks.indexWhere((task) => task['id'].toString() == id);

      if (taskIndex == -1) {
        return Response.notFound(jsonEncode({'message': 'Task with ID $id not found'}), headers: _header);
      }

      _tasks.removeAt(taskIndex);
      return Response.ok(jsonEncode({'message': 'Task deleted successfully'}), headers: _header);
    });

    return router;
  }
}
