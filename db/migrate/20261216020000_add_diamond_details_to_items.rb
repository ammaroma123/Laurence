class AddDiamondDetailsToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :diamond_carat, :decimal, precision: 8, scale: 3
    add_column :items, :diamond_clarity, :string
    add_column :items, :diamond_color, :string
  end
end
