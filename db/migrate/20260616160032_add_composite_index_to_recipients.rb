class AddCompositeIndexToRecipients < ActiveRecord::Migration[7.1]
  def change
    add_index :recipients, [:campaign_id, :status]

    # Redundant now: the composite index above covers campaign_id-only lookups
    # via its leading column.
    remove_index :recipients, :campaign_id, name: "index_recipients_on_campaign_id"
  end
end
