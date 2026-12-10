# Geo search: performance fix and rollout

London, nearest first: before 10517 ms, after 345 ms. All 8 searches are in bench/geo_results.csv, with identical results before and after.

The plan went from filtering about 950,000 rows to a Bitmap Index Scan on index_events_on_coordinates_geography.

Rollout: run the migration (it builds the index concurrently, no table lock)., check the index is valid, then deploy the code.

Rollbak: DROP INDEX CONCURRENTLY index_events_on_coordinates_geography;