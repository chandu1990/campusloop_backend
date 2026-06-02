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

ActiveRecord::Schema[8.0].define(version: 2026_06_02_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "branches", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "location"
    t.text "description"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "slug"], name: "index_branches_on_tenant_id_and_slug", unique: true
    t.index ["tenant_id"], name: "index_branches_on_tenant_id"
  end

  create_table "chat_participants", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.bigint "user_id", null: false
    t.datetime "last_read_at"
    t.datetime "joined_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "hidden_at"
    t.index ["chat_id", "user_id"], name: "index_chat_participants_on_chat_id_and_user_id", unique: true
    t.index ["chat_id"], name: "index_chat_participants_on_chat_id"
    t.index ["hidden_at"], name: "index_chat_participants_on_hidden_at"
    t.index ["user_id"], name: "index_chat_participants_on_user_id"
  end

  create_table "chat_requests", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "requester_id", null: false
    t.bigint "recipient_id", null: false
    t.integer "status", default: 0, null: false
    t.text "message"
    t.datetime "responded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["recipient_id", "status"], name: "index_chat_requests_on_recipient_id_and_status"
    t.index ["recipient_id"], name: "index_chat_requests_on_recipient_id"
    t.index ["requester_id", "recipient_id"], name: "index_chat_requests_on_requester_id_and_recipient_id", unique: true
    t.index ["requester_id"], name: "index_chat_requests_on_requester_id"
    t.index ["tenant_id"], name: "index_chat_requests_on_tenant_id"
  end

  create_table "chats", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "group_id"
    t.integer "chat_type", default: 0, null: false
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id"], name: "index_chats_on_group_id"
    t.index ["tenant_id"], name: "index_chats_on_tenant_id"
  end

  create_table "comments", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "post_id", null: false
    t.bigint "user_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "gif_url"
    t.index ["post_id", "created_at"], name: "index_comments_on_post_id_and_created_at"
    t.index ["post_id"], name: "index_comments_on_post_id"
    t.index ["tenant_id"], name: "index_comments_on_tenant_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "event_rsvps", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.bigint "user_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id", "user_id"], name: "index_event_rsvps_on_event_id_and_user_id", unique: true
    t.index ["event_id"], name: "index_event_rsvps_on_event_id"
    t.index ["user_id"], name: "index_event_rsvps_on_user_id"
  end

  create_table "events", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "branch_id"
    t.bigint "creator_id", null: false
    t.string "title", null: false
    t.text "description"
    t.string "location"
    t.datetime "starts_at", null: false
    t.datetime "ends_at"
    t.integer "status", default: 0, null: false
    t.integer "event_type", default: 0, null: false
    t.integer "max_attendees"
    t.integer "rsvps_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_events_on_branch_id"
    t.index ["creator_id"], name: "index_events_on_creator_id"
    t.index ["status"], name: "index_events_on_status"
    t.index ["tenant_id", "starts_at"], name: "index_events_on_tenant_id_and_starts_at"
    t.index ["tenant_id"], name: "index_events_on_tenant_id"
  end

  create_table "group_memberships", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "user_id", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id", "user_id"], name: "index_group_memberships_on_group_id_and_user_id", unique: true
    t.index ["group_id"], name: "index_group_memberships_on_group_id"
    t.index ["user_id"], name: "index_group_memberships_on_user_id"
  end

  create_table "groups", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "branch_id"
    t.string "name", null: false
    t.integer "group_type", default: 0, null: false
    t.integer "batch_year"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_groups_on_branch_id"
    t.index ["tenant_id", "name"], name: "index_groups_on_tenant_id_and_name"
    t.index ["tenant_id"], name: "index_groups_on_tenant_id"
  end

  create_table "likes", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "user_id", null: false
    t.bigint "post_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_likes_on_post_id"
    t.index ["tenant_id"], name: "index_likes_on_tenant_id"
    t.index ["user_id", "post_id"], name: "index_likes_on_user_id_and_post_id", unique: true
    t.index ["user_id"], name: "index_likes_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.bigint "user_id", null: false
    t.text "content"
    t.integer "message_type", default: 0, null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "gif_url"
    t.index ["chat_id", "created_at"], name: "index_messages_on_chat_id_and_created_at"
    t.index ["chat_id"], name: "index_messages_on_chat_id"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "user_id", null: false
    t.string "notifiable_type"
    t.bigint "notifiable_id"
    t.integer "notification_type", null: false
    t.string "title", null: false
    t.text "body"
    t.jsonb "data", default: {}
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable_type_and_notifiable_id"
    t.index ["tenant_id"], name: "index_notifications_on_tenant_id"
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "posts", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "user_id", null: false
    t.bigint "branch_id"
    t.text "content"
    t.integer "post_type", default: 0, null: false
    t.string "hashtags", default: [], array: true
    t.jsonb "mentions", default: []
    t.bigint "shared_post_id"
    t.boolean "published", default: true, null: false
    t.integer "likes_count", default: 0, null: false
    t.integer "comments_count", default: 0, null: false
    t.integer "shares_count", default: 0, null: false
    t.integer "reported_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_posts_on_branch_id"
    t.index ["hashtags"], name: "index_posts_on_hashtags", using: :gin
    t.index ["shared_post_id"], name: "index_posts_on_shared_post_id"
    t.index ["tenant_id", "created_at"], name: "index_posts_on_tenant_id_and_created_at"
    t.index ["tenant_id"], name: "index_posts_on_tenant_id"
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "reports", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "reporter_id", null: false
    t.string "reportable_type", null: false
    t.bigint "reportable_id", null: false
    t.text "reason", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reportable_type", "reportable_id"], name: "index_reports_on_reportable_type_and_reportable_id"
    t.index ["reporter_id", "reportable_type", "reportable_id"], name: "index_reports_on_reporter_and_reportable", unique: true
    t.index ["reporter_id"], name: "index_reports_on_reporter_id"
    t.index ["tenant_id", "status"], name: "index_reports_on_tenant_id_and_status"
    t.index ["tenant_id"], name: "index_reports_on_tenant_id"
  end

  create_table "tenants", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "app_name", null: false
    t.string "logo_url"
    t.string "primary_color", default: "#1e40af"
    t.string "secondary_color", default: "#3b82f6"
    t.string "homepage_background_url"
    t.text "institution_details"
    t.jsonb "settings", default: {}
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "accent_color", default: "#A8C960"
    t.index ["slug"], name: "index_tenants_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "branch_id"
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.integer "role", default: 0, null: false
    t.integer "batch_year"
    t.text "bio"
    t.string "current_company"
    t.string "current_position"
    t.string "skills", default: [], array: true
    t.string "interests", default: [], array: true
    t.jsonb "social_links", default: {}
    t.jsonb "achievements", default: []
    t.jsonb "contact_preferences", default: {}
    t.integer "online_status", default: 0, null: false
    t.datetime "last_seen_at"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "email_verified_at"
    t.string "confirmation_token"
    t.datetime "confirmation_sent_at"
    t.string "invitation_token"
    t.datetime "invitation_sent_at"
    t.boolean "password_setup_required", default: false, null: false
    t.boolean "alumni_of_institution", default: false, null: false
    t.index ["batch_year"], name: "index_users_on_batch_year"
    t.index ["branch_id"], name: "index_users_on_branch_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.index ["skills"], name: "index_users_on_skills", using: :gin
    t.index ["tenant_id", "email"], name: "index_users_on_tenant_id_and_email", unique: true
    t.index ["tenant_id"], name: "index_users_on_tenant_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "branches", "tenants"
  add_foreign_key "chat_participants", "chats"
  add_foreign_key "chat_participants", "users"
  add_foreign_key "chat_requests", "tenants"
  add_foreign_key "chat_requests", "users", column: "recipient_id"
  add_foreign_key "chat_requests", "users", column: "requester_id"
  add_foreign_key "chats", "groups"
  add_foreign_key "chats", "tenants"
  add_foreign_key "comments", "posts"
  add_foreign_key "comments", "tenants"
  add_foreign_key "comments", "users"
  add_foreign_key "event_rsvps", "events"
  add_foreign_key "event_rsvps", "users"
  add_foreign_key "events", "branches"
  add_foreign_key "events", "tenants"
  add_foreign_key "events", "users", column: "creator_id"
  add_foreign_key "group_memberships", "groups"
  add_foreign_key "group_memberships", "users"
  add_foreign_key "groups", "branches"
  add_foreign_key "groups", "tenants"
  add_foreign_key "likes", "posts"
  add_foreign_key "likes", "tenants"
  add_foreign_key "likes", "users"
  add_foreign_key "messages", "chats"
  add_foreign_key "messages", "users"
  add_foreign_key "notifications", "tenants"
  add_foreign_key "notifications", "users"
  add_foreign_key "posts", "branches"
  add_foreign_key "posts", "posts", column: "shared_post_id"
  add_foreign_key "posts", "tenants"
  add_foreign_key "posts", "users"
  add_foreign_key "reports", "tenants"
  add_foreign_key "reports", "users", column: "reporter_id"
  add_foreign_key "users", "branches"
  add_foreign_key "users", "tenants"
end
