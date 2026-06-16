FactoryBot.define do
  factory :campaign do
    title { "Spring promo" }

    # Campaign validates recipients presence, so every campaign gets at least
    # one. Override the count with `create(:campaign, recipients_count: 3)`.
    transient do
      recipients_count { 1 }
    end

    after(:build) do |campaign, evaluator|
      if campaign.recipients.empty?
        evaluator.recipients_count.times do
          campaign.recipients << build(:recipient, campaign: campaign)
        end
      end
    end
  end
end
