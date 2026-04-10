class CreateVisits < ActiveRecord::Migration[8.1]
  def change
    create_table :visits do |t|
      t.references :shortened_url, null: false, foreign_key: true
      t.inet :ip_address, null: false
      t.string :country, null: false, default: "Unknown"
      t.string :city, null: false, default: "Unknown"

      t.timestamps
    end
  end
end
