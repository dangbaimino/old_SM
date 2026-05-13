class ReportsController < ApplicationController
  def show
    if params[:month]
      @center_date = Date.parse(params[:month] + "-01")
      date_range = @center_date.all_month
    else
      @center_date = Date.current
      date_range = case params[:range]
             when 'this_year' then Time.current.all_year
             when 'last_30_days' then 30.days.ago.beginning_of_day..Time.current.end_of_day
              when 'last_year' then 1.year.ago.all_year
             else Time.current.all_month
             end
    end
    @current_range = params[:range] || 'this_month'


    # --- Logic hiển thị ---
    if params[:source].present?
      @source = params[:source]
      @source_report_data = OrderDetailReport.generate(source: @source, center_date: @center_date, params: params)
     # render 'source_report'
     elsif params[:group_pattern_id].present?
    # --- THÊM MỚI LOGIC NÀY ---
      @group_pattern_id = params[:group_pattern_id]
      @group_pattern_report_data = GroupPatternReport.generate(
      group_pattern_id: @group_pattern_id, 
      center_date: @center_date, 
      params: params
    )

    else
      @date_range = date_range
      @report_data = OrderReport.generate(date_range: @date_range,  params: params)
     # render 'dashboard'
    end
  end
end