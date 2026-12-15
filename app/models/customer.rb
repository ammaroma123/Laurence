class Customer < ApplicationRecord
  has_many :purchases, foreign_key: :supplier_id, dependent: :restrict_with_error, inverse_of: :supplier
  has_many :supplied_watches, class_name: "Watch", foreign_key: :supplier_id, dependent: :restrict_with_error, inverse_of: :supplier
  has_many :sales, dependent: :restrict_with_error
  has_one_attached :id_photo

  validates :name, presence: true

  normalizes :phone, with: ->(p) { p.to_s.gsub(/[^\d+]/, "").presence }
  normalizes :email, with: ->(e) { e.to_s.strip.downcase.presence }

  scope :search, ->(q) {
    next all if q.blank?
    term = "%#{sanitize_sql_like(q.strip)}%"
    digits = q.gsub(/[^\d]/, "")
    rel = where("customers.name ILIKE :t OR customers.email ILIKE :t OR customers.national_id ILIKE :t", t: term)
    digits.present? ? rel.or(where("customers.phone LIKE ?", "%#{digits}%")) : rel
  }

  def label
    [ name, phone ].compact_blank.join(" · ")
  end
end
