require "rails_helper"

RSpec.describe DispatchCampaignJob, type: :job do
  include ActiveJob::TestHelper

  before { allow(RecipientDelivery).to receive(:call) }

  it "marks a pending campaign as processing" do
    campaign = create(:campaign)

    described_class.new.perform(campaign.id)

    expect(campaign.reload).to be_processing
  end

  it "delivers each queued recipient through RecipientDelivery" do
    campaign = create(:campaign, recipients_count: 3)

    described_class.new.perform(campaign.id)

    campaign.recipients.each do |recipient|
      expect(RecipientDelivery).to have_received(:call).with(recipient)
    end
  end

  it "delivers only the queued recipients" do
    campaign = create(:campaign, recipients_count: 2)
    already_sent, still_queued = campaign.recipients.order(:id).to_a
    already_sent.sent!

    described_class.new.perform(campaign.id)

    expect(RecipientDelivery).to have_received(:call).with(still_queued)
    expect(RecipientDelivery).not_to have_received(:call).with(already_sent)
  end

  it "re-enqueues itself to keep draining when work remains" do
    campaign = create(:campaign)

    expect {
      described_class.new.perform(campaign.id)
    }.to have_enqueued_job(described_class).with(campaign.id)
  end

  context "when nothing is left to deliver" do
    it "completes the campaign without delivering or re-enqueuing" do
      campaign = create(:campaign)
      campaign.recipients.each(&:sent!)

      expect {
        described_class.new.perform(campaign.id)
      }.not_to have_enqueued_job(described_class)

      expect(campaign.reload).to be_completed
      expect(RecipientDelivery).not_to have_received(:call)
    end
  end
end
