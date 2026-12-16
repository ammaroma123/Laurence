class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  # A shop employee works in one shop. With no shop picked, a login reaches every shop.
  belongs_to :store, optional: true

  enum :role, Access::ROLES.keys.index_by(&:itself), default: "staff"

  # The login is an email address or a plain name (shop employees often have no work email).
  normalizes :email_address, with: ->(e) { e.strip.downcase }
  validates :email_address, presence: true, uniqueness: true, format: { with: /\A\S+\z/, message: "can't have spaces" }
  validates :password, length: { minimum: 6 }, allow_nil: true
  validates :store, presence: { message: "must be picked for a shop employee" }, if: :staff?
  before_validation { self.store = nil if admin? || owner? }

  scope :active, -> { where(active: true) }

  def may?(permission) = Access.allows?(role, permission)
  def full_access? = may?(:manage)
  def stores = store_id ? Store.where(id: store_id) : Store.ordered
  def display_name = name.presence || email_address
  def role_name = Access::ROLE_NAMES[role]
end
