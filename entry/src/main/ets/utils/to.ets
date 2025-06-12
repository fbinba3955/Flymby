import { ToResult } from '../viewmodel/ToResult';

export default function to<T>(promise: Promise<T>): Promise<ToResult<T>> {
  return promise
    .then((result: T) => {
      return { error: null, result } as ToResult<T>;
    })
    .catch((err: Error) => {
      return { error: err, result: null } as ToResult<T>;
    });
}