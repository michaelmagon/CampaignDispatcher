class Campaigns::SchedulesController < ApplicationController
  before_action :set_campaign

  def create
    return redirect_to(@campaign, alert: "Only pending campaigns can be scheduled.") unless @campaign.pending?

    scheduled_at = Time.zone.parse(params.dig(:campaign, :scheduled_at).to_s)

    if scheduled_at.nil? || scheduled_at <= Time.current
      redirect_to @campaign, alert: "Pick a time in the future."
    else
      @campaign.update!(scheduled_at: scheduled_at)
      redirect_to @campaign, notice: "Scheduled to send #{scheduled_at.strftime("%b %-d, %Y at %-l:%M %p")}."
    end
  end

  def destroy
    @campaign.update!(scheduled_at: nil)
    redirect_to @campaign, notice: "Schedule canceled."
  end

  private
    def set_campaign
      @campaign = Campaign.find(params[:campaign_id])
    end
end
