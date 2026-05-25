class AddGifUrlToMessages < ActiveRecord::Migration[8.0]
  def change
    add_column :messages, :gif_url, :string
  end
end
