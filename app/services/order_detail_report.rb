class OrderDetailReport
  attr_reader :source, :center_date, :params

  def initialize(source:, center_date:, params: {})
    @source = source
    @center_date = center_date
    @params = params
    
    @orders_in_month = Order.where(created_at: @center_date.all_month, source: @source)
    @order_lines_in_month = OrderLine.joins(:order).where(orders: { id: @orders_in_month.select(:id) })
  end

  def self.generate(source:, center_date:, params: {})
    new(source: source, center_date: center_date, params: params).generate_data
  end

  def generate_data
    {
      overview: six_month_overview,
      special_codes_summary: special_codes_summary_data, # Đã đổi tên
      group_patterns: products_by_group_pattern_data,
      orders: paginated_orders
    }
  end

  private

  # ... (phương thức six_month_overview và paginated_orders giữ nguyên) ...
  def six_month_overview
    overview_data = {}
    (-3..2).each do |month_offset|
      date = @center_date.advance(months: month_offset)
      range = date.all_month
      
      orders_in_month = Order.where(created_at: range, source: @source)
      
      overview_data[date.strftime('%m/%Y')] = {
        count: orders_in_month.count,
        revenue: orders_in_month.joins(:order_lines).sum('order_lines.quantity * order_lines.sell_price')
       
      }
    end
    overview_data
  end
  
  def paginated_orders
    @orders_in_month.order(created_at: :desc).page(params[:page])
  end


  # --- PHẦN SỬA ĐỔI ---
  def special_codes_summary_data
    code_groups = {
      'DH' => "products.code LIKE 'DH%'",
      'VN057' => "products.code LIKE 'VN057%'",
      'VN048' => "products.code LIKE 'VN048%'",
      'BD078' => "products.code LIKE 'BD078%'",
      'BD046' => "products.code LIKE 'BD046%'",
      'VM036' => "products.code LIKE 'VM036%'",
      'CH'    => "products.code LIKE 'CH%'"
    }
    group_expression = "CASE " + code_groups.map { |name, condition| "WHEN #{condition} THEN '#{name}'" }.join(' ') + " END"
    
    base_query = @order_lines_in_month.joins(:product)
                                     .where(code_groups.values.join(' OR '))
                                     .group(Arel.sql(group_expression))
    
    quantities = base_query.sum(:quantity)
    revenues = base_query.sum('order_lines.quantity * order_lines.sell_price')

    (quantities.keys | revenues.keys).each_with_object({}) do |name, hash|
      hash[name] = { quantity: quantities[name] || 0, revenue: revenues[name] || 0 }
    end.sort_by { |_name, data| data[:quantity] }.reverse.to_h
  end

  def products_by_group_pattern_data
    base_query = @order_lines_in_month.joins(product: :group_pattern)
                                     .group('group_patterns.id')
    
    quantities = base_query.sum(:quantity)
    revenues = base_query.sum('order_lines.quantity * order_lines.sell_price')

    (quantities.keys | revenues.keys).each_with_object({}) do |name, hash|
      hash[name] = { quantity: quantities[name] || 0, revenue: revenues[name] || 0 }
    end.sort_by { |_name, data| data[:quantity] }.reverse.to_h
  end
end