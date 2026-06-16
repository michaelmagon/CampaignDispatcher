class AddScheduledAtToCampaigns < ActiveRecord::Migration[7.1]
  def change
    add_column :campaigns, :scheduled_at, :datetime
    # Backs the poller's "pending + due" lookup.
    add_index :campaigns, [:status, :scheduled_at]
  end
end
