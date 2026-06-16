require "rails_helper"

RSpec.describe "Campaigns", type: :request do
  describe "POST /campaigns" do
    context "with a title and recipients" do
      let(:params) do
        {
          campaign: {
            title: "Spring promo",
            recipients_list: "Ada Lovelace, ada@example.com\nAlan Turing, +44 20 7946 0958"
          }
        }
      end

      it "creates the campaign" do
        expect { post campaigns_path, params: params }.to change(Campaign, :count).by(1)
      end

      it "creates a recipient per line" do
        expect { post campaigns_path, params: params }.to change(Recipient, :count).by(2)
      end

      it "parses each recipient's name and contact" do
        post campaigns_path, params: params

        recipients = Campaign.last.recipients.order(:id)
        expect(recipients.map { |recipient| [recipient.name, recipient.contact] }).to eq(
          [["Ada Lovelace", "ada@example.com"], ["Alan Turing", "+44 20 7946 0958"]]
        )
      end

      it "starts the campaign pending with every recipient queued" do
        post campaigns_path, params: params

        campaign = Campaign.last
        expect(campaign).to be_pending
        expect(campaign.recipients).to all(be_queued)
      end

      it "redirects to the campaign" do
        post campaigns_path, params: params
        expect(response).to redirect_to(Campaign.last)
      end
    end

    context "without a title" do
      let(:params) { { campaign: { title: "", recipients_list: "Ada, ada@example.com" } } }

      it "does not create a campaign" do
        expect { post campaigns_path, params: params }.not_to change(Campaign, :count)
      end

      it "responds 422 Unprocessable Entity" do
        post campaigns_path, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "without any recipients" do
      let(:params) { { campaign: { title: "Nobody", recipients_list: "" } } }

      it "does not create a campaign" do
        expect { post campaigns_path, params: params }.not_to change(Campaign, :count)
      end

      it "responds 422 Unprocessable Entity" do
        post campaigns_path, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "POST /campaigns/:campaign_id/reset" do
    it "returns recipients to queued and the campaign to pending" do
      campaign = create(:campaign, status: :completed, recipients_count: 2)
      campaign.recipients.each { |r| r.update!(status: :sent, attempts: 2) }

      post campaign_reset_path(campaign)

      expect(campaign.reload).to be_pending
      expect(campaign.recipients.reload).to all(be_queued)
    end

    it "clears a pending schedule" do
      campaign = create(:campaign, scheduled_at: 1.day.from_now)

      post campaign_reset_path(campaign)

      expect(campaign.reload.scheduled_at).to be_nil
    end

    it "redirects to the campaign with a notice" do
      campaign = create(:campaign, status: :completed)

      post campaign_reset_path(campaign)

      expect(response).to redirect_to(campaign)
      expect(flash[:notice]).to be_present
    end
  end

  describe "DELETE /campaigns/:id" do
    it "deletes the campaign" do
      campaign = create(:campaign)
      expect { delete campaign_path(campaign) }.to change(Campaign, :count).by(-1)
    end

    it "deletes the campaign's recipients" do
      campaign = create(:campaign, recipients_count: 3)
      expect { delete campaign_path(campaign) }.to change(Recipient, :count).by(-3)
    end

    it "redirects to the campaign list with a notice" do
      campaign = create(:campaign)

      delete campaign_path(campaign)

      expect(response).to redirect_to(root_path)
      expect(response).to have_http_status(:see_other)
      expect(flash[:notice]).to be_present
    end
  end
end
