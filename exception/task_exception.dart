class TaskException implements Exception {
  late final String message;
  TaskException({required this.message});

  @override
  String toString() {
    return message;
  }
}
