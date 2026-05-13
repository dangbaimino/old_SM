class HornReportGenerator
  attr_reader :date_range, :component_map

  def initialize(date_range)
    @date_range = date_range
    @component_map = build_component_map
  end

  def generate
    order_lines = HornOrderLine.joins(:horn_order).where(horn_orders: { created_at: @date_range })

    overview = calculate_overview(order_lines)
    blank_quantity = calculate_blank(order_lines)
    base_product_stats = calculate_base_product_stats(order_lines)
    composite_product_stats = calculate_composite_product_stats(order_lines)

    {
      overview: overview,
      base_product_stats: base_product_stats,
      composite_product_stats: composite_product_stats,
      total_blank: blank_quantity
    }
  end

  private

  # --- PHẦN LOGIC NỀN TẢNG ---

  def calculate_blank(order_lines)
     total_blank = 0
     order_lines.each do |line|
        total_blank += 1 if line.quantity.blank?
     end
     total_blank
  end
  def build_component_map
    component_map = {}
    HornProduct.find_each do |p|
      # Logic cho sản phẩm Gộp (dùng Regular Expression)
      if match = p.code.match(/^(\d+)X(.+)/)
        quantity = match[1].to_i
        base_code = match[2]
        component_map[p.code] = { base_code => quantity }
      # Logic cho sản phẩm SET
      elsif p.sub_code.present?
        components = {}
        p.sub_code.split(',').each { |sub_code| components[sub_code.strip] = 1 }
        component_map[p.code] = components
      end
    end
    component_map
  end

  def resolve_to_base_products(product_code, quantity)
    # Nếu là sản phẩm Gộp hoặc SET, quy đổi về các sản phẩm con
    if @component_map.key?(product_code)
      base_products = {}
      @component_map[product_code].each do |base_code, multiplier|
        base_products[base_code] = multiplier * quantity 
      end
      return base_products
    end
    # Nếu là sản phẩm đơn lẻ
    { product_code => quantity }
  end

  # --- PHẦN TÍNH TOÁN CHO BÁO CÁO ---
  def calculate_overview(order_lines)
    orders = HornOrder.where(created_at: @date_range)
    total_products = 0
    total_revenue = 0

    all_products = HornProduct.all.index_by(&:code)

    order_lines.each do |line|
      next if line.quantity.blank?
      base_products = resolve_to_base_products(line.horn_product.code, line.quantity) 
      base_products.each do |code, qty|
        product = all_products[code]
        next if product.blank? || qty.blank?
        total_products += qty #unless qty.blank?
        total_revenue += qty * product.base_price.to_f unless product.base_price.blank?
      end
    end

    {
      total_orders: orders.count,
      total_shipping: orders.sum(:shipping_fee),
      total_products: total_products,
      total_revenue: total_revenue
    }
  end

  def calculate_base_product_stats(order_lines)
    stats = Hash.new { |h, k| h[k] = { total_sold: 0, sold_in: Hash.new(0) } }

    order_lines.each do |line|
      next if line.quantity.blank?
      line_product_code = line.horn_product.code
      is_composite = @component_map.key?(line_product_code)

      base_products = resolve_to_base_products(line_product_code, line.quantity)

      base_products.each do |base_code, qty|
        stats[base_code][:total_sold] += qty
        stats[base_code][:sold_in][line_product_code] += line.quantity if is_composite
      end
    end
    stats
  end

  def calculate_composite_product_stats(order_lines)
    order_lines.joins(:horn_product)
               .where(horn_products: { code: @component_map.keys })
               .group('horn_products.code')
               .sum(:quantity)
  end
end