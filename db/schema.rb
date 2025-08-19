# encoding: UTF-8
# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 20201111040108) do

  create_table "branch_games", force: :cascade do |t|
    t.integer  "branch_id",    limit: 4
    t.integer  "game_id",      limit: 4
    t.integer  "position",     limit: 4
    t.datetime "created_at",             null: false
    t.datetime "updated_at",             null: false
    t.integer  "user_team_id", limit: 4
  end

  create_table "branch_sub_categories", force: :cascade do |t|
    t.integer  "branch_id",       limit: 4
    t.integer  "sub_category_id", limit: 4
    t.integer  "position",        limit: 4
    t.datetime "created_at",                null: false
    t.datetime "updated_at",                null: false
  end

  create_table "branches", force: :cascade do |t|
    t.string   "name",       limit: 191, null: false
    t.datetime "created_at",             null: false
    t.datetime "updated_at",             null: false
  end

  create_table "companies", force: :cascade do |t|
    t.string "name",       limit: 191
    t.string "wbd_number", limit: 191
  end

  create_table "games", force: :cascade do |t|
    t.string  "name",       limit: 191
    t.integer "company_id", limit: 4
    t.string  "oss_number", limit: 191
  end

  create_table "games_user_teams", id: false, force: :cascade do |t|
    t.integer "game_id",      limit: 4, null: false
    t.integer "user_team_id", limit: 4, null: false
  end

  create_table "human_costs", force: :cascade do |t|
    t.string   "month",      limit: 191
    t.integer  "year",       limit: 4
    t.integer  "branch_id",  limit: 4
    t.decimal  "cost",                   precision: 10
    t.datetime "created_at",                            null: false
    t.datetime "updated_at",                            null: false
  end

  create_table "main_categories", force: :cascade do |t|
    t.string "en_name", limit: 191
    t.string "ja_name", limit: 191
  end

  create_table "manuals", force: :cascade do |t|
    t.string   "version",            limit: 191
    t.datetime "created_at",                            null: false
    t.datetime "updated_at",                            null: false
    t.string   "en_filename",        limit: 191
    t.string   "en_content_type",    limit: 191
    t.integer  "en_file_size",       limit: 4
    t.datetime "en_file_updated_at"
    t.string   "ja_filename",        limit: 191
    t.string   "ja_content_type",    limit: 191
    t.integer  "ja_file_size",       limit: 4
    t.datetime "ja_file_updated_at"
    t.integer  "active_flag",        limit: 4
    t.binary   "en_file_data",       limit: 4294967295
    t.binary   "ja_file_data",       limit: 4294967295
  end

  create_table "permissions", force: :cascade do |t|
    t.string   "key",               limit: 191
    t.integer  "category",          limit: 4
    t.integer  "permit",            limit: 4
    t.boolean  "access_all_branch", limit: 1
    t.integer  "user_group_id",     limit: 4
    t.datetime "created_at",                    null: false
    t.datetime "updated_at",                    null: false
  end

  create_table "roles_users", id: false, force: :cascade do |t|
    t.integer "role_id", limit: 4, null: false
    t.integer "user_id", limit: 4, null: false
  end

  create_table "sessions", force: :cascade do |t|
    t.string   "session_id", limit: 191,   null: false
    t.text     "data",       limit: 65535
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "sessions", ["session_id"], name: "index_sessions_on_session_id", unique: true, using: :btree
  add_index "sessions", ["updated_at"], name: "index_sessions_on_updated_at", using: :btree

  create_table "settings", force: :cascade do |t|
    t.string   "key",        limit: 191
    t.string   "value",      limit: 191
    t.datetime "created_at",             null: false
    t.datetime "updated_at",             null: false
  end

  create_table "sub_categories", force: :cascade do |t|
    t.string  "en_name",          limit: 191
    t.string  "ja_name",          limit: 191
    t.integer "main_category_id", limit: 4
  end

  create_table "system_notifications", force: :cascade do |t|
    t.text     "details",           limit: 65535
    t.string   "message_key",       limit: 191
    t.integer  "notification_type", limit: 4
    t.boolean  "read",              limit: 1,     default: false
    t.integer  "target_id",         limit: 4
    t.string   "target_type",       limit: 191
    t.integer  "user_id",           limit: 4
    t.datetime "created_at",                                      null: false
    t.datetime "updated_at",                                      null: false
  end

  add_index "system_notifications", ["target_type", "target_id"], name: "index_system_notifications_on_target_type_and_target_id", using: :btree
  add_index "system_notifications", ["user_id"], name: "index_system_notifications_on_user_id", using: :btree

  create_table "user_groups", force: :cascade do |t|
    t.string   "name",         limit: 191
    t.datetime "created_at",               null: false
    t.datetime "updated_at",               null: false
    t.integer  "locked_by_id", limit: 4
    t.datetime "locked_at"
  end

  create_table "user_task_logs", force: :cascade do |t|
    t.datetime "task_start"
    t.datetime "task_end"
    t.datetime "deleted_at"
    t.integer  "count",            limit: 4
    t.text     "comment",          limit: 65535
    t.integer  "action_id",        limit: 4
    t.integer  "category_id",      limit: 4
    t.integer  "game_id",          limit: 4
    t.integer  "user_id",          limit: 4
    t.integer  "user_work_log_id", limit: 4
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "added_by_id",      limit: 4
    t.integer  "updated_by_id",    limit: 4
  end

  add_index "user_task_logs", ["user_id"], name: "index_user_task_logs_on_user_id", using: :btree
  add_index "user_task_logs", ["user_work_log_id"], name: "index_user_task_logs_on_user_work_log_id", using: :btree

  create_table "user_teams", force: :cascade do |t|
    t.string "name", limit: 191
  end

  create_table "user_work_logs", force: :cascade do |t|
    t.datetime "work_start"
    t.datetime "work_end"
    t.datetime "deleted_at"
    t.integer  "user_id",       limit: 4
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "added_by_id",   limit: 4
    t.integer  "updated_by_id", limit: 4
    t.boolean  "forced_end",    limit: 1, default: false
  end

  create_table "users", force: :cascade do |t|
    t.string   "user_id",                limit: 191,   default: "",    null: false
    t.string   "encrypted_password",     limit: 191,   default: "",    null: false
    t.string   "reset_password_token",   limit: 191
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",          limit: 4,     default: 0,     null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string   "current_sign_in_ip",     limit: 191
    t.string   "last_sign_in_ip",        limit: 191
    t.string   "name",                   limit: 191
    t.datetime "deleted_at"
    t.text     "sign_in_detail_hash",    limit: 65535
    t.string   "timezone",               limit: 191
    t.string   "locale",                 limit: 191
    t.integer  "user_team_id",           limit: 4
    t.integer  "branch_id",              limit: 4
    t.datetime "created_at",                                           null: false
    t.datetime "updated_at",                                           null: false
    t.integer  "user_group_id",          limit: 4
    t.boolean  "is_permanent",           limit: 1,     default: false
    t.integer  "employee_number",        limit: 4
  end

  add_index "users", ["deleted_at"], name: "index_users_on_deleted_at", using: :btree
  add_index "users", ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, using: :btree
  add_index "users", ["user_id", "deleted_at"], name: "index_users_on_user_id_and_deleted_at", unique: true, using: :btree

  create_table "version_associations", force: :cascade do |t|
    t.integer "version_id",       limit: 4
    t.string  "foreign_key_name", limit: 191, null: false
    t.integer "foreign_key_id",   limit: 4
  end

  add_index "version_associations", ["foreign_key_name", "foreign_key_id"], name: "index_version_associations_on_foreign_key", using: :btree
  add_index "version_associations", ["version_id"], name: "index_version_associations_on_version_id", using: :btree

  create_table "versions", force: :cascade do |t|
    t.string   "item_type",      limit: 191,        null: false
    t.integer  "item_id",        limit: 4,          null: false
    t.string   "event",          limit: 191,        null: false
    t.string   "whodunnit",      limit: 191
    t.text     "object",         limit: 4294967295
    t.datetime "created_at"
    t.text     "object_changes", limit: 4294967295
    t.integer  "transaction_id", limit: 4
  end

  add_index "versions", ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id", using: :btree
  add_index "versions", ["transaction_id"], name: "index_versions_on_transaction_id", using: :btree

  add_foreign_key "system_notifications", "users"
end
