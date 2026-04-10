class CreateShortenedUrls < ActiveRecord::Migration[8.1]
  def change
    create_table :shortened_urls do |t|
      t.references :user, null: false, foreign_key: true
      t.string :short_code, null: false
      t.text :target_url, null: false
      t.string :title, null: false
      t.integer :clicks_count, default: 0
      t.datetime :deleted_at, index: true

      t.timestamps
    end

    add_index :shortened_urls, :short_code, unique: true, where: "deleted_at IS NULL"
  end
end
