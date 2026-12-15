class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  # Staff work in one store. The owner (store empty) sees and switches between all.
  belongs_to :store, optional: true

  enum :role, { owner: "owner", staff: "staff" }, default: "staff"

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  validates :email_address, presence: true, uniqueness: true

  validates :store, presence: { message: "must be picked for staff" }, unless: :owner?

  def stores = owner? ? Store.ordered : Store.where(id: store_id)
  def display_name = name.presence || email_address
end
