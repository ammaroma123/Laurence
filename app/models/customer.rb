class Customer < ApplicationRecord
  has_many :purchases, foreign_key: :supplier_id, dependent: :restrict_with_error, inverse_of: :supplier
  has_many :supplied_items, class_name: "Item", foreign_key: :supplier_id, dependent: :restrict_with_error, inverse_of: :supplier
  has_many :sales, dependent: :restrict_with_error
  ID_TYPES = [ "QID", "Passport", "GCC ID", "Driving licence", "Other" ].freeze
  # ID / passport copies: front, back, photo or PDF.
  has_many_attached :id_documents

  validates :id_type, inclusion: { in: ID_TYPES }, allow_blank: true
  validate :id_documents_are_images_or_pdf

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

  def id_expired? = id_expires_on.present? && id_expires_on < Date.current

  def label
    [ name, phone ].compact_blank.join(" · ")
  end

  private

  def id_documents_are_images_or_pdf
    id_documents.each do |doc|
      next if doc.content_type.to_s.start_with?("image/") || doc.content_type == "application/pdf"
      errors.add(:id_documents, "must be photos or PDF files")
    end
  end
end
