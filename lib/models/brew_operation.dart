enum OperationStatus { pending, running, success, error }

class BrewOperation {
  final String id;
  final String packageName;
  final String type; // 'install', 'uninstall', 'upgrade'
  final bool isCask;
  OperationStatus status;
  String? message;
  DateTime timestamp;

  BrewOperation({
    required this.id,
    required this.packageName,
    required this.type,
    required this.isCask,
    this.status = OperationStatus.pending,
    this.message,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get isDone => status == OperationStatus.success || status == OperationStatus.error;
}
