class StockOutLine < ApplicationRecord
  belongs_to :stock_out_document
  belongs_to :horn_product, optional: true

  # Virtual attribute
  attr_accessor :product_code

  validates :quantity,
            presence: true,
            numericality: { greater_than: 0 }

  #validates :product_id, presence: { message: "không tồn tại theo mã sản phẩm" }

  # Khi hiển thị form: nếu @product_code nil thì lấy product.code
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
 

 
end
