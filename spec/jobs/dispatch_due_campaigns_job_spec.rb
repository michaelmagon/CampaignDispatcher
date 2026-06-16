require "rails_helper"

RSpec.describe DispatchDueCampaignsJob do
  # Don't actually drain campaigns here; just verify what gets picked up.
  before { allow(DispatchCampaignJob).to receive(:perform_later) }

  it "dispatches a campaign whose scheduled time has passed" do
    campaign = create(:campaign, scheduled_at: 1.minute.ago)

    described_class.perform_now

    expect(DispatchCampaignJob).to have_received(:perform_later).with(campaign.id)
    expect(campaign.reload).to be_processing
  end

  it "ignores campaigns scheduled in the future" do
    create(:campaign, scheduled_at: 1.hour.from_now)

    described_class.perform_now

    expect(DispatchCampaignJob).not_to have_received(:perform_later)
  end

  it "ignores campaigns with no schedule" do
    create(:campaign, scheduled_at: nil)

    described_class.perform_now

    expect(DispatchCampaignJob).not_to have_received(:perform_later)
  end

  it "ignores campaigns that are no longer pending" do
    create(:campaign, scheduled_at: 1.minute.ago, status: :completed)

    described_class.perform_now

    expect(DispatchCampaignJob).not_to have_received(:perform_later)
  end
end
