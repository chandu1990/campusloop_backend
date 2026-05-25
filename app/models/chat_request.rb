class ChatRequest < ApplicationRecord
  belongs_to :tenant
  belongs_to :requester, class_name: "User"
  belongs_to :recipient, class_name: "User"

  enum :status, { pending: 0, accepted: 1, declined: 2 }

  validates :requester_id, uniqueness: { scope: :recipient_id }
  validate :cannot_request_self

  scope :incoming_for, ->(user) { where(recipient: user) }
  scope :outgoing_for, ->(user) { where(requester: user) }

  def self.accepted_between?(user_a, user_b)
    where(status: :accepted)
      .where(requester: user_a, recipient: user_b)
      .or(where(status: :accepted, requester: user_b, recipient: user_a))
      .exists?
  end

  def self.pending_from_to(requester, recipient)
    find_by(requester: requester, recipient: recipient, status: :pending)
  end

  def self.create_or_refresh!(tenant:, requester:, recipient:, message: nil)
    record = find_by(requester: requester, recipient: recipient)

    if record&.accepted?
      return record
    end

    if record
      record.update!(status: :pending, message: message, responded_at: nil)
      return record
    end

    create!(tenant: tenant, requester: requester, recipient: recipient, message: message)
  end

  def accept!
    transaction do
      update!(status: :accepted, responded_at: Time.current)
      Chat.find_or_create_direct!(tenant: tenant, user_a: requester, user_b: recipient)
    end
  end

  def decline!
    update!(status: :declined, responded_at: Time.current)
  end

  def self.reset_between!(user_a, user_b)
    where(requester: user_a, recipient: user_b)
      .or(where(requester: user_b, recipient: user_a))
      .find_each(&:decline!)
  end

  private

  def cannot_request_self
    errors.add(:recipient, "cannot be yourself") if requester_id == recipient_id
  end
end
