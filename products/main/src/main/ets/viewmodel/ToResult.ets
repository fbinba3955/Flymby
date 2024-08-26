export interface ToResult<T> {
  error: Error | null;
  result: T | null;
}