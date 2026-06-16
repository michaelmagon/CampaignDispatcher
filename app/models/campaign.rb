class Campaign < ApplicationRecord
  has_many :recipients, dependent: :destroy

  enum :status, %i[ pending processing completed ], default: :pending

  scope :reverse_chronologically, -> { order(created_at: :desc) }
  # Pending campaigns whose scheduled send time has arrived.
  scope :due, -> { pending.where(scheduled_at: ..Time.current) }

  validates :title, presence: true
  validates :recipients, presence: true

  # Derived state: a pending campaign with a send time set is "scheduled"
  # (no dedicated enum value).
  def scheduled?
    pending? && scheduled_at?
  end

  def display_status
    scheduled? ? "scheduled" : status
  end

  after_update_commit :broadcast_status, if: :saved_change_to_status?

  def broadcast_progress
    broadcast_replace_to self,
      target: ActionView::RecordIdentifier.dom_id(self, :progress),
      partial: "campaigns/progress", locals: { campaign: self }
  end

  def broadcast_row
    broadcast_replace_to "campaigns",
      target: ActionView::RecordIdentifier.dom_id(self),
      partial: "campaigns/campaign", locals: { campaign: self }
  end

  # Returns the campaign to a fresh, sendable state: every recipient back to
  # queued with a cleared attempt counter, and the campaign back to pending
  # with no pending schedule. Intended for testing and demos.
  def reset!
    transaction do
      recipients.update_all(status: Recipient.statuses[:queued], attempts: 0, updated_at: Time.current)
      update!(status: :pending, scheduled_at: nil)
    end
  end

  def recipients_list
    @recipients_list ||= recipients.map { |recipient| "#{recipient.name}, #{recipient.contact}" }.join("\n")
  end

  def recipients_list=(text)
    @recipients_list = text
    self.recipients = Recipient.parse(text)
  end

  private
    def broadcast_status
      broadcast_replace_to self,
        target: ActionView::RecordIdentifier.dom_id(self, :status),
        partial: "campaigns/status", locals: { campaign: self }
      broadcast_progress
      broadcast_row
    end
end
