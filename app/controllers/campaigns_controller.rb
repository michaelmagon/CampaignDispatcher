class CampaignsController < ApplicationController
  before_action :set_campaign, only: [:show, :destroy]

  def index
    @pagy, @campaigns = pagy(Campaign.reverse_chronologically.includes(:recipients), limit: 10)
    @campaign = Campaign.new
  end

  def show
    @campaign = Campaign.find(params[:id])
    @pagy, @recipients = pagy(@campaign.recipients, limit: 20)
  end

  def create
    @campaign = Campaign.new(campaign_params)

    if @campaign.save
      redirect_to @campaign, notice: "Campaign created with #{@campaign.recipients.size} recipients."
    else
      @pagy, @campaigns = pagy(Campaign.reverse_chronologically.includes(:recipients), limit: 10)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @campaign.destroy
    redirect_to root_path, notice: "Campaign deleted along with its recipients.", status: :see_other
  end

  private
  def campaign_params
    params.require(:campaign).permit(:title, :recipients_list)
  end

  def set_campaign
    @campaign = Campaign.find(params[:id])
  end
end
