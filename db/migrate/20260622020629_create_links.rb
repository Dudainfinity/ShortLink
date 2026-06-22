class CreateLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :links do |t|
      t.string :original_url, null: false
      t.string :short_code
      t.integer :clicks_count, null: false, default: 0

      t.timestamps
    end
    # Índice único: garante unicidade do código e torna o lookup do redirect O(log n).
    add_index :links, :short_code, unique: true
  end
end
