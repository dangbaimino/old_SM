class StockInDocument < ApplicationRecord
  has_many :stock_in_lines, dependent: :destroy
  accepts_nested_attributes_for :stock_in_lines, allow_destroy: true
    
  SOURCES  = ["Bixgo", "42 Hàng Bạc"]
 
  STATUSES = %w[draft approved].freeze
  before_validation :generate_number, on: :create


  validates :reference_number,
  presence: { message: "Số hoá đơn không được để trống" },
  uniqueness: {
    scope: :source_type,
    message: "Số hoá đơn không được trùng"
  }
  validates :source_type, inclusion: { in: SOURCES }
  validates :status, inclusion: { in: STATUSES }
validate  :must_have_at_least_one_line
  def approved?
    status == "approved"
  end



  private

  def must_have_at_least_one_line
    if stock_in_lines.reject(&:marked_for_destruction?).blank?
      errors.add(:base, "Phiếu nhap kho phải có ít nhất một sản phẩm")
    end
  end
  def generate_number
    return if reference_number.present?
    case source_type  
    when "42 Hàng bạc"
      prefix = "HB"
    when "Bixgo"
      prefix = "BG"
    end
    last_number = StockInDocument.where(source_type: source_type )
                              .order(id: :desc)
                              .pluck(:reference_number)
                              .first
    last_seq = last_number.to_s.gsub(/\D/, "").to_i
    self.reference_number = "#{prefix}#{(last_seq + 1).to_s.rjust(6, "0")}"
  end
end
