class Campaigns::DispatchesController < ApplicationController
  before_action :set_campaign, only: :create

  def create
    Rails.logger.info "Dispatching campaign #{@campaign.id} with title: #{@campaign.title}"
    DispatchCampaignJob.perform_later(@campaign.id)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @campaign, notice: "Campaign is being sent." }
    end
  end

  private

  def set_campaign
    @campaign = Campaign.find(params[:campaign_id])
  end
end
