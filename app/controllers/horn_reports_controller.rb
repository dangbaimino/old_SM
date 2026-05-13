class HornReportsController < ApplicationController
  def index
    # Xác định khoảng thời gian (sẽ làm chi tiết sau, tạm lấy tháng này)
 #   @date_range = Time.current.all_month

    if params[:month]
      @center_date = Date.parse(params[:month] + "-01")
      @date_range = @center_date.all_month
    else
      @center_date = Date.current
      @date_range = case params[:range]
             when 'this_year' then Time.current.all_year
             when 'last_30_days' then 30.days.ago.beginning_of_day..Time.current.end_of_day
             when 'last_year' then 1.year.ago.all_year
             else Time.current.all_month
             end
    end
    @current_range = params[:range] || 'this_month'


    # Gọi Service Object để lấy dữ liệu báo cáo
    @report = HornReportGenerator.new(@date_range).generate
  end
end