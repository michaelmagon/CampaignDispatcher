require "rails_helper"

# Verifies the show page updates in real time (Turbo Streams over Action Cable)
# as a campaign is dispatched — no page reload happens after the initial visit.
RSpec.describe "Dispatching a campaign", type: :system, js: true do
  it "updates the progress, recipients, and status live" do
    campaign = Campaign.create!(
      title: "Live send",
      recipients_list: "Ada Lovelace, ada@example.com\nAlan Turing, alan@example.com"
    )
    first, second = campaign.recipients.order(:id).to_a

    visit campaign_path(campaign)

    # Initial state: the progress frame lazy-loads from its endpoint and every
    # recipient is still queued.
    expect(page).to have_content("Sent 0 of 2")
    within("#recipient_#{first.id}")  { expect(page).to have_content("queued") }
    within("#recipient_#{second.id}") { expect(page).to have_content("queued") }

    # Make sure the browser's Action Cable subscription is live before we
    # trigger broadcasts, so nothing is missed.
    wait_for_cable_connection

    # Dispatch the campaign. The inline adapter drains it fully, broadcasting
    # each delivery and the status transitions.
    DispatchCampaignJob.perform_later(campaign.id)

    # The page reflects the changes via Turbo Streams — we never reloaded it.
    expect(page).to have_content("Sent 2 of 2")
    within("#recipient_#{first.id}")  { expect(page).to have_content("sent") }
    within("#recipient_#{second.id}") { expect(page).to have_content("sent") }
    expect(page).to have_content("completed")
  end

  private
    def wait_for_cable_connection
      Timeout.timeout(Capybara.default_max_wait_time) do
        sleep 0.05 until ActionCable.server.connections.any?
      end
      sleep 0.3 # let the stream subscription settle after connecting
    end
end
