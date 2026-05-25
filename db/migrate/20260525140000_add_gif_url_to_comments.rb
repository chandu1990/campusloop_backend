class AddGifUrlToComments < ActiveRecord::Migration[8.0]
  def change
    add_column :comments, :gif_url, :string
    change_column_null :comments, :content, true
  end
end
