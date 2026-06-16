class Campaigns::ResetsController < ApplicationController
  before_action :set_campaign

  def create
    @campaign.reset!
    redirect_to @campaign, notice: "Campaign reset — all recipients back to queued."
  end

  private
    def set_campaign
      @campaign = Campaign.find(params[:campaign_id])
    end
end
