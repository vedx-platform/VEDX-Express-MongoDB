/**
 * Utility to generate standard BaseListResponse from a queried array of items
 * where the repository fetched (limit + 1) records.
 *
 * @param items Array of items returned from the database (potentially containing limit + 1 items)
 * @param limit Requested page limit
 * @param getCursor Function to extract the cursor string from an item (defaults to item.id)
 */
export function paginateResult(items, limit, getCursor = (item) => String(item?.id ?? '')) {
    const hasMore = items.length > limit;
    const data = hasMore ? items.slice(0, limit) : items;
    const lastRecord = data.length > 0 ? data[data.length - 1] : null;
    return {
        data,
        nextCursor: hasMore && lastRecord ? getCursor(lastRecord) : null,
    };
}
