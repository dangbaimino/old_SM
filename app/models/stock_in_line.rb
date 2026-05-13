class StockInLine < ApplicationRecord
  belongs_to :stock_in_document
  belongs_to :horn_product, optional: true  # ALLOW NIL BEFORE MAPPING

  attr_accessor :product_code

  #before_validation :inject_product_code_from_product
  #validate :resolve_product_code

  validates :quantity, numericality: { greater_than: 0 }

  # Form hiển thị mã sản phẩm
  def product_code
    @product_code || horn_product&.code
  end

def product_code
    return nil if horn_product_id.blank?
    return HornProduct.find(horn_product_id).code
  end

  def product_code=(attr)
    unless attr.blank?
      v_product = HornProduct.find_by_code(attr.strip)
      self.horn_product_id = v_product.id
    end
  end
  
  private

  # Nếu form không truyền product_code (khi render lại), dùng product.code
  def inject_product_code_from_product
    if @product_code.blank? && horn_product.present?
      @product_code = horn_product.code
    end
  end

  # Sinh product_id từ product_code
  def resolve_product_code
    return if @product_code.blank?

    prod = HornProduct.find_by(code: product_code.strip)

    if prod.present?
      self.horn_product_id = prod.id
    else
      errors.add(:product_code, "Mã sản phẩm không tồn tại")
    end
  end
end
