class CreateGautamiConnectSchema < ActiveRecord::Migration[8.0]
  def change
    enable_extension "pg_trgm" unless extension_enabled?("pg_trgm")

    create_table :tenants do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :app_name, null: false
      t.string :logo_url
      t.string :primary_color, default: "#1e40af"
      t.string :secondary_color, default: "#3b82f6"
      t.string :homepage_background_url
      t.text :institution_details
      t.jsonb :settings, default: {}
      t.boolean :active, default: true, null: false

      t.timestamps
    end
    add_index :tenants, :slug, unique: true

    create_table :branches do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.string :location
      t.text :description
      t.boolean :active, default: true, null: false

      t.timestamps
    end
    add_index :branches, [:tenant_id, :slug], unique: true

    create_table :users do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :branch, foreign_key: true
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.integer :role, default: 0, null: false
      t.integer :batch_year
      t.text :bio
      t.string :current_company
      t.string :current_position
      t.string :skills, array: true, default: []
      t.string :interests, array: true, default: []
      t.jsonb :social_links, default: {}
      t.jsonb :achievements, default: []
      t.jsonb :contact_preferences, default: {}
      t.integer :online_status, default: 0, null: false
      t.datetime :last_seen_at
      t.boolean :active, default: true, null: false

      t.timestamps
    end
    add_index :users, [:tenant_id, :email], unique: true
    add_index :users, :role
    add_index :users, :batch_year
    add_index :users, :skills, using: :gin

    create_table :posts do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :branch, foreign_key: true
      t.text :content
      t.integer :post_type, default: 0, null: false
      t.string :hashtags, array: true, default: []
      t.jsonb :mentions, default: []
      t.references :shared_post, foreign_key: { to_table: :posts }
      t.boolean :published, default: true, null: false
      t.integer :likes_count, default: 0, null: false
      t.integer :comments_count, default: 0, null: false
      t.integer :shares_count, default: 0, null: false
      t.integer :reported_count, default: 0, null: false

      t.timestamps
    end
    add_index :posts, [:tenant_id, :created_at]
    add_index :posts, :hashtags, using: :gin

    create_table :comments do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false

      t.timestamps
    end
    add_index :comments, [:post_id, :created_at]

    create_table :likes do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true

      t.timestamps
    end
    add_index :likes, [:user_id, :post_id], unique: true

    create_table :events do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :branch, foreign_key: true
      t.references :creator, null: false, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.text :description
      t.string :location
      t.datetime :starts_at, null: false
      t.datetime :ends_at
      t.integer :status, default: 0, null: false
      t.integer :event_type, default: 0, null: false
      t.integer :max_attendees
      t.integer :rsvps_count, default: 0, null: false

      t.timestamps
    end
    add_index :events, [:tenant_id, :starts_at]
    add_index :events, :status

    create_table :event_rsvps do |t|
      t.references :event, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :status, default: 0, null: false

      t.timestamps
    end
    add_index :event_rsvps, [:event_id, :user_id], unique: true

    create_table :groups do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :branch, foreign_key: true
      t.string :name, null: false
      t.integer :group_type, default: 0, null: false
      t.integer :batch_year
      t.text :description

      t.timestamps
    end
    add_index :groups, [:tenant_id, :name]

    create_table :group_memberships do |t|
      t.references :group, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :role, default: 0, null: false

      t.timestamps
    end
    add_index :group_memberships, [:group_id, :user_id], unique: true

    create_table :chats do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :group, foreign_key: true
      t.integer :chat_type, default: 0, null: false
      t.string :name

      t.timestamps
    end

    create_table :chat_participants do |t|
      t.references :chat, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :last_read_at
      t.datetime :joined_at, null: false

      t.timestamps
    end
    add_index :chat_participants, [:chat_id, :user_id], unique: true

    create_table :messages do |t|
      t.references :chat, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content
      t.integer :message_type, default: 0, null: false
      t.datetime :read_at

      t.timestamps
    end
    add_index :messages, [:chat_id, :created_at]

    create_table :notifications do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :notifiable_type
      t.bigint :notifiable_id
      t.integer :notification_type, null: false
      t.string :title, null: false
      t.text :body
      t.jsonb :data, default: {}
      t.datetime :read_at

      t.timestamps
    end
    add_index :notifications, [:user_id, :read_at]
    add_index :notifications, [:notifiable_type, :notifiable_id]

    create_table :reports do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :reporter, null: false, foreign_key: { to_table: :users }
      t.string :reportable_type, null: false
      t.bigint :reportable_id, null: false
      t.text :reason, null: false
      t.integer :status, default: 0, null: false

      t.timestamps
    end
    add_index :reports, [:reportable_type, :reportable_id]
    add_index :reports, [:tenant_id, :status]
  end
end
