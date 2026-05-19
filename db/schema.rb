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

ActiveRecord::Schema[8.1].define(version: 2026_05_18_113029) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "account_transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.datetime "created_at", null: false
    t.string "kind", null: false
    t.bigint "order_id", null: false
    t.string "reference", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_account_transactions_on_account_id"
    t.index ["order_id", "kind"], name: "index_account_transactions_on_order_id_and_kind", unique: true
    t.index ["order_id"], name: "index_account_transactions_on_order_id"
    t.index ["reference"], name: "index_account_transactions_on_reference", unique: true
    t.check_constraint "amount > 0::numeric", name: "account_transactions_amount_positive"
    t.check_constraint "kind::text = ANY (ARRAY['debit'::character varying::text, 'reversal'::character varying::text])", name: "account_transactions_kind_valid"
  end

  create_table "accounts", force: :cascade do |t|
    t.decimal "balance", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_accounts_on_user_id", unique: true
    t.check_constraint "balance >= 0::numeric", name: "accounts_balance_non_negative"
  end

  create_table "orders", force: :cascade do |t|
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "status", default: "created", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id"], name: "index_orders_on_user_id"
    t.check_constraint "amount > 0::numeric", name: "orders_amount_positive"
    t.check_constraint "status::text = ANY (ARRAY['created'::character varying::text, 'successful'::character varying::text, 'cancelled'::character varying::text])", name: "orders_status_valid"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "account_transactions", "accounts"
  add_foreign_key "account_transactions", "orders"
  add_foreign_key "accounts", "users"
  add_foreign_key "orders", "users"
end
