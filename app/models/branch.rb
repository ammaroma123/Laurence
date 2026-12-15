# A city where a store keeps stock (Doha, Dubai, Hong Kong). Values are shown in
# the branch currency and converted to QAR with a rate the owner keeps up to date.
class Branch < ApplicationRecord
  CURRENCIES = %w[QAR AED HKD USD EUR SAR KWD BHD OMR CHF GBP].freeze

  belongs_to :store
  has_many :items, dependent: :restrict_with_error
  has_many :holders, dependent: :restrict_with_error

  validates :name, presence: true
  validates :currency, inclusion: { in: CURRENCIES }
  validates :rate_to_qar, numericality: { greater_than: 0 }

  def to_qar(amount) = (amount.to_d * rate_to_qar).round(2)
end
