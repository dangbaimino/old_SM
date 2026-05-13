class StockOutDocument < ApplicationRecord
  has_many :stock_out_lines, dependent: :destroy
  accepts_nested_attributes_for :stock_out_lines, allow_destroy: true

  before_validation :generate_number, on: :create

 STATUSES = %w[draft approved].freeze

  # Virtual attribute để bind với select_box

  
  
  #validates :issued_on, :warehouse_id, presence: true
  validate  :must_have_lines
 

  scope :recent, -> { order( id: :desc) }
  def approved?
    status == "approved"
  end

  def draft?
    status != "approved"
  end
  private

  def must_have_lines
    if stock_out_lines.reject(&:marked_for_destruction?).empty?
      errors.add(:base, "Phiếu xuất kho phải có ít nhất một dòng sản phẩm")
    end
  end

  def generate_number
    return if number.present?
  
      prefix = "SO"
  
    last_number = StockOutDocument.order(id: :desc)
                              .pluck(:number)
                              .first

    last_seq = last_number.to_s.gsub(/\D/, "").to_i
    self.number = "#{prefix}#{(last_seq + 1).to_s.rjust(6, "0")}"
  end
end
