class DebtModel {
  final String id;
  final String personName;
  final String type; // 'i_owe' (عليّ دين) or 'owes_me' (لي عند الغير)
  final double amount;
  final double paidAmount;
  final DateTime? dueDate;
  final String? note;
  final String status; // 'active', 'settled'
  final DateTime createdAt;

  const DebtModel({
    required this.id,
    required this.personName,
    required this.type,
    required this.amount,
    this.paidAmount = 0.0,
    this.dueDate,
    this.note,
    this.status = 'active',
    required this.createdAt,
  });

  double get remainingAmount => (amount - paidAmount).clamp(0.0, double.infinity);
  bool get isSettled => paidAmount >= amount || status == 'settled';
  double get progress => amount > 0 ? (paidAmount / amount).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'type': type,
      'amount': amount,
      'paid_amount': paidAmount,
      'due_date': dueDate?.toIso8601String(),
      'note': note,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'] as String,
      personName: map['person_name'] as String,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0.0,
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date'] as String) : null,
      note: map['note'] as String?,
      status: map['status'] as String? ?? 'active',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  DebtModel copyWith({
    String? id,
    String? personName,
    String? type,
    double? amount,
    double? paidAmount,
    DateTime? dueDate,
    String? note,
    String? status,
    DateTime? createdAt,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

