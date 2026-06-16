require "rails_helper"

RSpec.describe Recipient, type: :model do
  describe "validations" do
    it "requires a contact" do
      recipient = build(:recipient, contact: nil)
      expect(recipient).not_to be_valid
      expect(recipient.errors[:contact]).to be_present
    end

    it "requires a campaign" do
      recipient = build(:recipient, campaign: nil)
      expect(recipient).not_to be_valid
      expect(recipient.errors[:campaign]).to be_present
    end
  end

  describe "defaults" do
    it "starts queued with no attempts" do
      recipient = build(:recipient)
      expect(recipient).to be_queued
      expect(recipient.attempts).to eq(0)
    end
  end

  describe ".parse" do
    it "builds an unsaved recipient per line" do
      recipients = described_class.parse("Ada Lovelace, ada@example.com\nAlan Turing, alan@example.com")

      expect(recipients.map { |r| [r.name, r.contact] }).to eq(
        [["Ada Lovelace", "ada@example.com"], ["Alan Turing", "alan@example.com"]]
      )
      expect(recipients).to all(be_new_record)
    end

    it "strips surrounding whitespace from name and contact" do
      recipients = described_class.parse("  Ada  ,   ada@example.com  ")

      expect(recipients.map { |r| [r.name, r.contact] }).to eq([["Ada", "ada@example.com"]])
    end

    it "skips lines without a contact" do
      recipients = described_class.parse("Ada, ada@example.com\n\nNo contact here\n   ")

      expect(recipients.map(&:contact)).to eq(["ada@example.com"])
    end

    it "returns nothing for blank input" do
      expect(described_class.parse("")).to be_empty
      expect(described_class.parse(nil)).to be_empty
    end
  end
end
