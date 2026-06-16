class AddAttemptsToRecipients < ActiveRecord::Migration[7.1]
  def change
    add_column :recipients, :attempts, :integer, default: 0, null: false
  end
end
