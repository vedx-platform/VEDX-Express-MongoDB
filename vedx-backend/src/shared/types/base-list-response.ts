export interface BaseListResponse<T> {
  data: T[];
  nextCursor: string | null;
}
