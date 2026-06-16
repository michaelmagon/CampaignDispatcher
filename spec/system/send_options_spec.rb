require "rails_helper"

RSpec.describe "Send options menu", type: :system, js: true do
  it "reveals send-now / schedule-for-later, then shows the schedule form" do
    campaign = create(:campaign)

    visit campaign_path(campaign)

    # The options and the schedule form start hidden.
    expect(page).to have_no_button("Send now")
    expect(page).to have_no_field("Schedule send", visible: :visible)

    click_button "Send campaign"
    expect(page).to have_button("Send now")
    expect(page).to have_button("Schedule for later")

    click_button "Schedule for later"
    expect(page).to have_field("Schedule send", visible: :visible)
    expect(page).to have_no_button("Send now") # menu closes
  end
end
