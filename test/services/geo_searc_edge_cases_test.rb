require "test_helper"

class GeoSearchEdgeCasesTest < ActiveSupport::TestCase
  test "search crosses the 180 degree line" do
    Event.create!(title: "Fiji", description: "x", source: "manual",
                  start_time: 1.day.from_now, coordinates: "POINT(179.95 -16.8)")
    assert_equal [ "Fiji" ], EventSearchService.new(lat: -16.8, lng: -179.95, radius: 25).search.map(&:title)
  end

  test "search picks the geography index" do
    Event.connection.execute("INSERT INTO events (title, source,  start_time, created_at, updated_at, coordinates) SELECT 'e', 'manual', now(), now(), now(), ST_Point(g % 360 - 180, g % 170 - 85, 4326) FROM generate_series(1, 2000) g")
    Event.connection.execute("ANALYZE events")
    sql = EventSearchService.new(lat: 51.5, lng: -0.13, radius: 25).search.to_sql
    assert_includes Event.connection.select_value("EXPLAIN (FORMAT JSON) #{sql}"), "index_events_on_coordinates_geography"
  end
end
