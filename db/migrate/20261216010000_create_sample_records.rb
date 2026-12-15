# Remembers which records are sample data, so they can be removed cleanly later.
class CreateSampleRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :sample_records do |t|
      t.string :record_type, null: false
      t.bigint :record_id, null: false
      t.timestamps
    end
    add_index :sample_records, %i[record_type record_id], unique: true
  end
end
