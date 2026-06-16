require "rails_helper"

RSpec.describe RecipientDelivery do
  let(:recipient) { create(:recipient) }

  describe ".call" do
    it "delivers through a new instance" do
      delivery = instance_double(described_class)
      allow(described_class).to receive(:new).with(recipient).and_return(delivery)
      allow(delivery).to receive(:call)

      described_class.call(recipient)

      expect(delivery).to have_received(:call)
    end
  end

  describe "#call" do
    subject(:delivery) { described_class.new(recipient) }

    context "when the send succeeds" do
      before { allow(delivery).to receive(:deliver) }

      it "marks the recipient as sent" do
        delivery.call
        expect(recipient.reload).to be_sent
      end

      it "does not touch the attempt counter" do
        expect { delivery.call }.not_to change { recipient.reload.attempts }
      end
    end

    context "when the send raises" do
      before { allow(delivery).to receive(:deliver).and_raise(StandardError, "boom") }

      it "increments the attempt counter" do
        expect { delivery.call }.to change { recipient.reload.attempts }.by(1)
      end

      it "leaves the recipient queued for another attempt" do
        delivery.call
        expect(recipient.reload).to be_queued
      end

      context "and the max attempts is reached" do
        before { recipient.update!(attempts: RecipientDelivery::MAX_ATTEMPTS - 1) }

        it "marks the recipient as failed" do
          delivery.call
          expect(recipient.reload).to be_failed
        end
      end
    end
  end

  describe "simulated sending" do
    # Exercise the real #deliver (not stubbed), skipping only the sleep.
    before { allow_any_instance_of(described_class).to receive(:sleep) }

    context "when the contact is on the failing domain" do
      let(:recipient) { create(:recipient, contact: "bounce@fail.com") }

      it "raises and records a failed attempt" do
        expect { described_class.call(recipient) }.to change { recipient.reload.attempts }.by(1)
      end

      it "marks the recipient failed once attempts are exhausted" do
        recipient.update!(attempts: RecipientDelivery::MAX_ATTEMPTS - 1)
        described_class.call(recipient)
        expect(recipient.reload).to be_failed
      end
    end

    context "when the contact is a normal address" do
      let(:recipient) { create(:recipient, contact: "ada@example.com") }

      it "marks the recipient sent" do
        described_class.call(recipient)
        expect(recipient.reload).to be_sent
      end
    end
  end
end
