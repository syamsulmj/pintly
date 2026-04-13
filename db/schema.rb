# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_13_071126) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "shortened_urls", force: :cascade do |t|
    t.integer "clicks_count", default: 0
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "short_code", null: false
    t.text "target_url", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["deleted_at"], name: "index_shortened_urls_on_deleted_at"
    t.index ["short_code"], name: "index_shortened_urls_on_short_code", unique: true, where: "(deleted_at IS NULL)"
    t.index ["user_id"], name: "index_shortened_urls_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name"
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "visits", force: :cascade do |t|
    t.string "city", default: "Unknown", null: false
    t.string "country", default: "Unknown", null: false
    t.datetime "created_at", null: false
    t.inet "ip_address", null: false
    t.decimal "latitude", precision: 9, scale: 6
    t.decimal "longitude", precision: 9, scale: 6
    t.bigint "shortened_url_id", null: false
    t.datetime "updated_at", null: false
    t.index ["shortened_url_id"], name: "index_visits_on_shortened_url_id"
  end

  add_foreign_key "shortened_urls", "users"
  add_foreign_key "visits", "shortened_urls"
end
