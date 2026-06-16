class RecipientDelivery
  MAX_ATTEMPTS = 3

  # Contacts on this domain always fail to send — a predictable hook for
  # exercising the retry/failure path in demos and tests.
  FAILING_DOMAIN = "@fail.com"

  DeliveryError = Class.new(StandardError)

  def self.call(recipient)
    new(recipient).call
  end

  def initialize(recipient)
    @recipient = recipient
  end

  def call
    deliver
    recipient.sent!
  # Generic rescue, can extend to handle specific delivery errors (e.g. network, SMTP, etc.)
  rescue => e
    record_failure(e)
  end

  private
    attr_reader :recipient

    def deliver
      sleep(rand(1..3)) # simulate sending
      raise DeliveryError, "unroutable contact #{recipient.contact}" if recipient.contact.to_s.downcase.end_with?(FAILING_DOMAIN)
    end

    def record_failure(error)
      recipient.increment!(:attempts)
      if recipient.attempts >= MAX_ATTEMPTS
        Rails.logger.error("RecipientDelivery: recipient #{recipient.id} failed after #{recipient.attempts} attempts: #{error.message}")
        recipient.failed!
      else
        Rails.logger.warn("RecipientDelivery: recipient #{recipient.id} retry #{recipient.attempts}/#{MAX_ATTEMPTS}: #{error.message}")
      end
    end
end
