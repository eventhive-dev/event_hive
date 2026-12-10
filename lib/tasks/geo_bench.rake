require "csv"

desc "Time 8 searches and fingerprint the result"
task "geo:bench" => :environment do
  run = Event.connection.index_name_exists?(:events,
     "index_events_on_coordinates_geography") ? "after" : "before"
  CSV.open("bench/geo_results.csv", "a") do |csv|
    { London: [ 51.51, -0.13 ], Lagos: [ 6.52, 3.38 ], Tromso: [ 69.65, 18.96 ],
      Suva: [ -18.14, 178.44 ] }.each do |city, (lat, lng)|
      [ nil, "date" ].each do |sort|
        t = Time.now
        ids = EventSearchService.new(lat: lat, lng: lng, radius: 25, sort_by: sort).search.map(&:id)
        csv << [ run, city, sort || "default", ((Time.now - t) * 1000).round,
                 Digest::MD5.hexdigest(ids.join(",")) ]
      end
    end
  end
end
