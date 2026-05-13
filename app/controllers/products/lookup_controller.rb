class Products::LookupController < ApplicationController
  def show
    v_code = params[:code]
    v_code = v_code.gsub(" ","") unless v_code.blank?

    product = Product.find_by(code: v_code)

    if product
      # Trả về dữ liệu JSON nếu tìm thấy sản phẩm
      render json: {
        found: true,
        name: product.name,
        # Tạo URL cho ảnh variant
        image_url: product.base_image_url
      }
    else
      # Trả về lỗi 404 với JSON nếu không tìm thấy
      render json: { found: false }, status: :not_found
    end
  end
end