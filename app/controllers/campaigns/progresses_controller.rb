class Campaigns::ProgressesController < ApplicationController
  def show
    @campaign = Campaign.includes(:recipients).find(params[:campaign_id])
  end
end
