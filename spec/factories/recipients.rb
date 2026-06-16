FactoryBot.define do
  factory :recipient do
    campaign
    sequence(:name) { |n| "Recipient #{n}" }
    sequence(:contact) { |n| "user#{n}@example.com" }
  end
end
