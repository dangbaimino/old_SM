class HornProducts::LookupController < ApplicationController
  def show
    tmp_code = ""
    if params[:code].present?
      tmp_code = params[:code].strip
     end 
    product = HornProduct.find_by(code: tmp_code)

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