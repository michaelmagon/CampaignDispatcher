class CreateRecipients < ActiveRecord::Migration[7.1]
  def change
    create_table :recipients do |t|
      t.references :campaign, null: false, foreign_key: true
      t.string :name
      t.string :contact, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
