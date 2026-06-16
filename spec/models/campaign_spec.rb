require "rails_helper"

RSpec.describe Campaign, type: :model do
  describe "validations" do
    it "requires a title" do
      campaign = build(:campaign, title: nil)
      expect(campaign).not_to be_valid
      expect(campaign.errors[:title]).to be_present
    end

    it "requires at least one recipient" do
      campaign = build(:campaign, recipients_count: 0)
      expect(campaign).not_to be_valid
      expect(campaign.errors[:recipients]).to be_present
    end
  end

  describe "defaults" do
    it "starts pending" do
      expect(build(:campaign)).to be_pending
    end
  end

  describe ".reverse_chronologically" do
    it "orders newest first" do
      older = create(:campaign, created_at: 2.days.ago)
      newer = create(:campaign, created_at: 1.day.ago)

      expect(described_class.reverse_chronologically).to eq([newer, older])
    end
  end

  describe "deletion" do
    it "destroys its recipients" do
      campaign = create(:campaign, recipients_count: 3)

      expect { campaign.destroy }.to change(Recipient, :count).by(-3)
    end
  end

  describe "#reset!" do
    it "returns every recipient to queued with a cleared attempt counter" do
      campaign = create(:campaign, recipients_count: 2)
      campaign.recipients.first.update!(status: :sent, attempts: 2)
      campaign.recipients.second.update!(status: :failed, attempts: 3)

      campaign.reset!

      expect(campaign.recipients.reload).to all(be_queued)
      expect(campaign.recipients.map(&:attempts)).to all(eq(0))
    end

    it "returns the campaign to pending and clears any schedule" do
      campaign = create(:campaign, status: :completed, scheduled_at: 1.day.from_now)

      campaign.reset!

      expect(campaign.reload).to be_pending
      expect(campaign.scheduled_at).to be_nil
    end
  end

  describe "#recipients_list=" do
    it "replaces recipients with the parsed lines" do
      campaign = Campaign.new(title: "Promo")

      campaign.recipients_list = "Ada, ada@example.com\nAlan, alan@example.com"

      expect(campaign.recipients.map { |r| [r.name, r.contact] }).to eq(
        [["Ada", "ada@example.com"], ["Alan", "alan@example.com"]]
      )
    end
  end

  describe "#recipients_list" do
    it "renders each recipient as a \"name, contact\" line" do
      campaign = Campaign.new(title: "Promo", recipients: [
        Recipient.new(name: "Ada", contact: "ada@example.com"),
        Recipient.new(name: "Alan", contact: "alan@example.com")
      ])

      expect(campaign.recipients_list).to eq("Ada, ada@example.com\nAlan, alan@example.com")
    end
  end
end
