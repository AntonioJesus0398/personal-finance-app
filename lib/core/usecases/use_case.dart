/// Base class for all use cases.
///
/// [Type] is the return type of the use case.
/// [Params] is the input parameters type. Use [NoParams] when no params needed.
abstract class UseCase<Output, Params> {
  Future<Output> execute(Params params);
}

/// Use this when a use case does not require input parameters.
class NoParams {
  const NoParams();
}
