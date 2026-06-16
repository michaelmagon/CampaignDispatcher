require "rails_helper"

RSpec.describe "Campaigns", type: :system do
  it "creates a campaign from the dashboard" do
    visit root_path

    fill_in "Title", with: "Launch"
    fill_in "Recipients", with: "Ada Lovelace, ada@example.com"
    click_button "Create campaign"

    expect(page).to have_content("Launch")
    expect(page).to have_content("ada@example.com")
  end
end
