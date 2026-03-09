import 'package:equatable/equatable.dart';

/// Core domain entity representing an employer or company.
class Employer extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;

  const Employer({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  Employer copyWith({String? id, String? name, DateTime? createdAt}) {
    return Employer(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, createdAt];
}
