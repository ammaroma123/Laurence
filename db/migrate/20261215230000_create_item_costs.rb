# Extra costs on a piece after buying it (transport, service, polishing...).
class CreateItemCosts < ActiveRecord::Migration[8.1]
  def change
    create_table :item_costs do |t|
      t.references :item, null: false, foreign_key: true
      t.string :description, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.date :spent_on, null: false
      t.references :user, foreign_key: true
      t.timestamps
    end
  end
end
