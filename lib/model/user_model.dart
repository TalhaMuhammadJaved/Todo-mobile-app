import 'package:todo_application_with_routing/model/todo_model.dart';

class User {
  String name;
  String email;
  String password;
  List<Todo>? userTodo = [];

  User({
    required this.name,
    required this.password,
    required this.email,
    this.userTodo,
  });
}
