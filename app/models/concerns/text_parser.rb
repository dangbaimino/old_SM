module TextParser
  extend ActiveSupport::Concern

  class_methods do
    def extract_product_code(ex_code)
      match = ex_code.match(/^(\d+)X([a-zA-Z]+([a-zA-Z0-9]*))$/)
      if match
        number = match[1]         # Số đầu tiên
        base_code = match[2]      # Chữ ngay sau 'X'
       return { base_code => number.to_i}
      else
        return { ex_code => 1 }
      end
    end
  end
end