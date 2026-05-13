class OrderReport
  attr_reader :date_range, :params
  def initialize(date_range:, params: {} )
    # Xác định các collection cơ sở dựa trên khoảng thời gian

    @date_range = date_range
    @params = params
    @orders = Order.where(created_at: date_range)
    @order_lines = OrderLine.joins(:order).where(orders: { id: @orders.select(:id) })
  end

  # Class method để dễ dàng gọi từ controller
  

  def self.generate(date_range:,  params: {})
    new(date_range: date_range, params: params).generate_data
  end

  # Phương thức chính để tổng hợp tất cả dữ liệu
  def generate_data
    {
      total_orders: total_orders_count,
      total_products: total_products_sold,
      total_revenue: total_revenue_calc,
      total_base_price: total_base_price_calc,
      orders_by_source: orders_by_source_data,
      products_by_group_pattern: products_by_group_pattern_data,
      special_codes_summary: special_codes_summary_data,
      total_shipping: total_shipping_calc,
      orders: paginated_orders   
    }
  end

  private
  
  def total_base_price_calc
    @order_lines.joins(product: :group_pattern)
                .sum('group_patterns.base_price * order_lines.quantity')
  end

  def total_shipping_calc
    @orders.sum(:shipping_fee)
  end

  def total_orders_count
    @orders.count
  end

  def total_products_sold
    @order_lines.sum(:quantity)
  end

  def total_revenue_calc
    # Giả định order_line có cột price
    @order_lines.sum('order_lines.quantity * order_lines.sell_price')
  end

  def orders_by_source_data
    counts = @orders.group(:source).count
    # Tính doanh thu theo source (giả định order_line có cột price)
    revenues = @orders.joins(:order_lines).group(:source).sum('order_lines.quantity * order_lines.sell_price')
    base_prices = @orders.joins(order_lines: { product: :group_pattern })
                       .group(:source)
                       .sum('order_lines.quantity * group_patterns.base_price')
    # Gộp hai kết quả lại
    all_sources = counts.keys | revenues.keys
    report_data = all_sources.each_with_object({}) do |source, hash|
      hash[source] = {
        count: counts[source] || 0,
        revenue: revenues[source] || 0,
        base_price: base_prices[source] || 0
      }
    end

    # Sắp xếp theo số đơn hàng giảm dần
    report_data.sort_by { |_source, data| data[:count] }.reverse.to_h


  end
  
  def products_by_group_pattern_data
      base_query = @order_lines.joins(product: :group_pattern)
                             .group('group_patterns.id')
    
    quantities = base_query.sum(:quantity)
    revenues = base_query.sum('order_lines.quantity * order_lines.sell_price')

    (quantities.keys | revenues.keys).each_with_object({}) do |name, hash|
      hash[name] = { quantity: quantities[name] || 0, revenue: revenues[name] || 0 }
    end.sort_by { |_name, data| data[:quantity] }.reverse.to_h            
  end

  def special_codes_summary_data 
    # Định nghĩa các nhóm mã cần tìm
    code_groups = {
      'VN057' => "products.code LIKE 'VN057%'",
      'VN048' => "products.code LIKE 'VN048%'",
      'BD078' => "products.code LIKE 'BD078%'",
      'BD046' => "products.code LIKE 'BD046%'",
      'VM036' => "products.code LIKE 'VM036%'",
      'CH'    => "products.code LIKE 'CH%'"
    }

    # Xây dựng câu lệnh CASE cho SQL để nhóm kết quả
    #group_expression = "CASE " + code_groups.map { |name, condition| "WHEN #{condition} THEN '#{name}'" }.join(' ') + " END"

    #@order_lines.joins(:product)
    #            .where(code_groups.values.join(' OR '))
    #            .group(Arel.sql(group_expression))
    #            .sum(:quantity)
    #            .sort_by { |_code_prefix, quantity| quantity } # Sắp xếp theo số lượng
    #            .reverse # Đảo ngược
    #            .to_h # Chuyển lại thành Hash

    group_expression = "CASE " + code_groups.map { |name, condition| "WHEN #{condition} THEN '#{name}'" }.join(' ') + " END"

    base_query = @order_lines.joins(:product)
                             .where(code_groups.values.join(' OR '))
                             .group(Arel.sql(group_expression))
    
    quantities = base_query.sum(:quantity)
    revenues = base_query.sum('order_lines.quantity * order_lines.sell_price')

    (quantities.keys | revenues.keys).each_with_object({}) do |name, hash|
      hash[name] = { quantity: quantities[name] || 0, revenue: revenues[name] || 0 }
    end.sort_by { |_name, data| data[:quantity] }.reverse.to_h
  end


  def paginated_orders
    
    @orders.order(created_at: :desc).page(params[:page])
  end

end