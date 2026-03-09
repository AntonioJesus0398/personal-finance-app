import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mis_finanzas/core/usecases/use_case.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/injection.dart';

/// Watches all employers reactively.
final employersStreamProvider = StreamProvider<List<Employer>>((ref) {
  return ref.watch(employerRepositoryProvider).watchAll();
});

/// Async notifier that handles create / update / delete actions.
class EmployersNotifier extends AsyncNotifier<List<Employer>> {
  @override
  Future<List<Employer>> build() async {
    return ref.read(getEmployersProvider).execute(const NoParams());
  }

  Future<void> create(Employer employer) async {
    await ref.read(createEmployerProvider).execute(employer);
    ref.invalidateSelf();
  }

  Future<void> edit(Employer employer) async {
    await ref.read(updateEmployerProvider).execute(employer);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await ref.read(deleteEmployerProvider).execute(id);
    ref.invalidateSelf();
  }
}

final employersNotifierProvider =
    AsyncNotifierProvider<EmployersNotifier, List<Employer>>(
        EmployersNotifier.new);
