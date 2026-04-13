class AddLatLongToVisits < ActiveRecord::Migration[8.1]
  def change
    add_column :visits, :latitude, :decimal, precision: 9, scale: 6
    add_column :visits, :longitude, :decimal, precision: 9, scale: 6
  end
end
