/// A standardized base model to parse PHP REST API response format.
class BaseResponse<T> {
  final bool status;
  final String message;
  final T? data;

  BaseResponse({
    required this.status,
    required this.message,
    this.data,
  });

  // TODO: Add generic factory fromJson mapping if needed, or implement in individual models
}
