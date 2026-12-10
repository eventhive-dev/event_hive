class AddGeographyIndexToEvents < ActiveRecord::Migration[7.2]
  disable_ddl_transaction!
  def change
    add_index :events, "geography(coordinates)", using: :gist, algorithm: :concurrently, name: "index_events_on_coordinates_geography"
  end
end
