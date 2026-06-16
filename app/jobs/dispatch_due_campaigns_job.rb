class DispatchDueCampaignsJob < ApplicationJob
  # Runs every minute (see config/schedule.yml). Picks up campaigns whose
  # scheduled send time has passed and kicks off their dispatch.
  def perform
    Campaign.due.find_each do |campaign|
      # Claim the campaign atomically: with_lock reloads the row under FOR
      # UPDATE, so re-checking pending? guards against an overlapping tick (or a
      # manual dispatch) that already moved it out of pending. Only the run that
      # wins the flip enqueues, so a campaign is never dispatched twice.
      claimed = campaign.with_lock do
        next false unless campaign.pending?
        campaign.processing!
        true
      end

      DispatchCampaignJob.perform_later(campaign.id) if claimed
    end
  end
end
