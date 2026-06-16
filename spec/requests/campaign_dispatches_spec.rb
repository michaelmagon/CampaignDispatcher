require "rails_helper"

RSpec.describe "Campaign dispatch", type: :request do
  before { allow(DispatchCampaignJob).to receive(:perform_later) }

  describe "POST /campaigns/:campaign_id/dispatch" do
    it "enqueues the dispatch job" do
      campaign = create(:campaign)

      post campaign_dispatch_path(campaign)

      expect(DispatchCampaignJob).to have_received(:perform_later).with(campaign.id)
    end

    it "redirects for an HTML request" do
      campaign = create(:campaign)

      post campaign_dispatch_path(campaign)

      expect(response).to redirect_to(campaign)
    end

    it "removes the send-options and schedule controls via Turbo Stream" do
      campaign = create(:campaign, scheduled_at: 1.day.from_now)

      post campaign_dispatch_path(campaign), headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include(%(action="remove" target="schedule_actions_campaign_#{campaign.id}"))
      expect(response.body).to include(%(action="remove" target="send_options_campaign_#{campaign.id}"))
    end
  end
end
