require "rails_helper"

RSpec.describe "Campaign schedules", type: :request do
  let(:campaign) { create(:campaign) }

  describe "POST /campaigns/:campaign_id/schedule" do
    it "schedules the campaign for a future time" do
      time = 1.day.from_now.change(sec: 0)

      post campaign_schedule_path(campaign), params: { campaign: { scheduled_at: time } }

      expect(campaign.reload.scheduled_at).to be_within(1.minute).of(time)
      expect(response).to redirect_to(campaign)
    end

    it "rejects a time in the past" do
      post campaign_schedule_path(campaign), params: { campaign: { scheduled_at: 1.hour.ago } }

      expect(campaign.reload.scheduled_at).to be_nil
    end

    it "refuses to schedule a campaign that is not pending" do
      campaign.completed!

      post campaign_schedule_path(campaign), params: { campaign: { scheduled_at: 1.day.from_now } }

      expect(campaign.reload.scheduled_at).to be_nil
    end
  end

  describe "DELETE /campaigns/:campaign_id/schedule" do
    it "cancels the schedule" do
      campaign.update!(scheduled_at: 1.day.from_now)

      delete campaign_schedule_path(campaign)

      expect(campaign.reload.scheduled_at).to be_nil
      expect(response).to redirect_to(campaign)
    end
  end
end
