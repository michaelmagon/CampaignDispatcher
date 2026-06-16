class Recipient < ApplicationRecord
  belongs_to :campaign

  # Parses a textarea of "name, contact" lines into unsaved recipients.
  def self.parse(text)
    text.to_s.each_line.filter_map do |line|
      name, contact = line.split(",", 2).map(&:strip)
      new(name: name, contact: contact) if contact.present?
    end
  end

  enum :status, %i[ queued sent failed ], default: :queued

  validates :contact, presence: true

  after_update_commit :broadcast_delivery, if: :saved_change_to_status?

  private
    def broadcast_delivery
      broadcast_replace_to campaign,
        target: ActionView::RecordIdentifier.dom_id(self),
        partial: "recipients/recipient", locals: { recipient: self }
      campaign.broadcast_progress
      campaign.broadcast_row
    end
end
