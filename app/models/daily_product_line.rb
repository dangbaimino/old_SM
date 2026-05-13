class DailyProductLine < ActiveRecord::Base
  belongs_to :daily_product
  belongs_to :product
  attr_accessor :product_code


  def product_code
    return nil if product.blank?
    product.code
  end
  
  def product_code=(attr)
    unless attr.blank?
      v_product = Product.find_by_code(attr.strip)
      self.product_id = v_product.id
    end
  end
end