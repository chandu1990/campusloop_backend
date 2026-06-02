class AddAccentColorToTenants < ActiveRecord::Migration[8.0]
  def change
    add_column :tenants, :accent_color, :string, default: "#A8C960"
  end
end
