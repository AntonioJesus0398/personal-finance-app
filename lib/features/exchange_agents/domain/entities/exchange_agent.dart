import 'package:equatable/equatable.dart';

/// Core domain entity representing an exchange agent.
class ExchangeAgent extends Equatable {
  final String id;
  final String name;
  final String? phone;
  final DateTime createdAt;

  const ExchangeAgent({
    required this.id,
    required this.name,
    this.phone,
    required this.createdAt,
  });

  ExchangeAgent copyWith({
    String? id,
    String? name,
    String? phone,
    DateTime? createdAt,
  }) {
    return ExchangeAgent(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, createdAt];
}
