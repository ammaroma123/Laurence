class CreateSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :settings do |t|
      t.string :shop_name, null: false, default: "Laurence"
      t.string :accent, null: false, default: "blue"
      t.string :address
      t.string :phone
      t.timestamps
    end
  end
end
