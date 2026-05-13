class GroupPatternReport
  attr_reader :group_pattern_id, :center_date, :params
  def initialize(group_pattern_id:, center_date:, params: {})
    @group_pattern_id = group_pattern_id
    @center_date = center_date
    @params = params
    
    # Scope cơ sở: các order line trong tháng chứa sản phẩm có group pattern tương ứng
    @order_lines_in_month = OrderLine.joins(:order, product: :group_pattern)
                                     .where(group_patterns: { id: @group_pattern_id }, 
                                            orders: { created_at: @center_date.all_month })
  end
  def self.generate(group_pattern_id:, center_date:, params: {})
    new(group_pattern_id: group_pattern_id, center_date: center_date, params: params).generate_data
  end
  def generate_data
    {
      overview: six_month_overview,
      orders_by_source: orders_by_source_data,
      orders: paginated_orders
    }
  end

   private

   def six_month_overview
    overview_data = {}
    # Lặp qua một "cửa sổ" 6 tháng: 3 tháng trước, tháng hiện tại, và 2 tháng sau
    (-3..2).each do |month_offset|
      date = @center_date.advance(months: month_offset)
      range = date.all_month
      
      # Xây dựng câu query cơ sở, lọc theo group_pattern và khoảng thời gian
      base_query = OrderLine.joins(:order, product: :group_pattern)
                            .where(orders: { created_at: range })
                            .where(group_patterns: { id: @group_pattern_id })
      
      # Đếm số đơn hàng duy nhất
      order_count = base_query.select(:order_id).distinct.count
      
      # Tính tổng doanh thu
      revenue = base_query.sum('order_lines.quantity * order_lines.sell_price')

      # Lưu kết quả vào hash
      overview_data[date.strftime('%m/%Y')] = {
        count: order_count,
        revenue: revenue
      }
    end
    overview_data
  end

  def orders_by_source_data
    # Bắt đầu với @order_lines_in_month đã được lọc sẵn theo Mẫu mã và Tháng
    base_query = @order_lines_in_month.joins(:order)

    # Đếm số đơn hàng duy nhất theo từng source
    counts = base_query.group('orders.source').distinct.count('orders.id')

    # Tính tổng doanh thu theo từng source
    revenues = base_query.group('orders.source').sum('order_lines.quantity * order_lines.sell_price')

    # Gộp hai kết quả lại
    all_sources = counts.keys | revenues.keys
    report_data = all_sources.each_with_object({}) do |source, hash|
      hash[source] = {
        count: counts[source] || 0,
        revenue: revenues[source] || 0
      }
    end

    # Sắp xếp theo số đơn hàng giảm dần
    report_data.sort_by { |_source, data| data[:count] }.reverse.to_h
  end
  
  def paginated_orders
    # Lấy danh sách các orderユニーク
    order_ids = @order_lines_in_month.select(:order_id).distinct
    Order.where(id: order_ids)
         .order(created_at: :desc)
         .page(params[:page])
  end
  
end