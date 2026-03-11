import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/database/app_database.dart';
import 'package:mis_finanzas/features/employers/data/models/employer_model.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';

void main() {
  final createdAt = DateTime(2024, 3, 10);

  group('EmployerModelMapper (toEntity)', () {
    test('maps all fields correctly', () {
      final row = EmployersTableData(
        id: 'emp-1',
        name: 'Acme Corp',
        createdAt: createdAt,
      );

      final entity = row.toEntity();

      expect(entity.id, 'emp-1');
      expect(entity.name, 'Acme Corp');
      expect(entity.createdAt, createdAt);
    });
  });

  group('EmployerEntityMapper (toCompanion)', () {
    test('produces insert companion with all fields', () {
      final employer = Employer(
        id: 'emp-1',
        name: 'Acme Corp',
        createdAt: createdAt,
      );

      final companion = employer.toCompanion();

      expect(companion.id.value, 'emp-1');
      expect(companion.name.value, 'Acme Corp');
      expect(companion.createdAt.value, createdAt);
    });
  });

  group('EmployerEntityMapper (toUpdateCompanion)', () {
    test('produces update companion with id and name only', () {
      final employer = Employer(
        id: 'emp-1',
        name: 'Acme Renamed',
        createdAt: createdAt,
      );

      final companion = employer.toUpdateCompanion();

      expect(companion.id.value, 'emp-1');
      expect(companion.name.value, 'Acme Renamed');
      // createdAt should be absent in update companion
      expect(companion.createdAt.present, isFalse);
    });
  });
}
