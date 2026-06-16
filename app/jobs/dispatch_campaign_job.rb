class DispatchCampaignJob < ApplicationJob
  BATCH = 100

  discard_on ActiveRecord::RecordNotFound

  def perform(campaign_id)
    campaign = Campaign.find(campaign_id)
    campaign.processing! if campaign.pending?

    batch = campaign.recipients.queued.limit(BATCH).to_a
    if batch.empty?
      campaign.completed!
      return
    end

    batch.each { |recipient| RecipientDelivery.call(recipient) }

    DispatchCampaignJob.perform_later(campaign.id)
  end
end
