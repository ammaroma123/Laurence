# People who hold our stock in a city (Naji in Dubai), and the people they pass
# pieces on to (Mohamed, Ali, Yasine). A tree under each branch.
class CreateHolders < ActiveRecord::Migration[8.1]
  def change
    create_table :holders do |t|
      t.references :branch, null: false, foreign_key: true
      t.references :parent, foreign_key: { to_table: :holders }
      t.string :name, null: false
      t.string :phone
      t.text :notes
      t.timestamps
    end
    add_reference :items, :holder, foreign_key: true
  end
end
