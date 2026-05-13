# app/services/stock/create_adjustment_service.rb
module Stock
  class CreateAdjustmentService
    class AdjustmentError < StandardError; end

    LineInput = Struct.new(:product, :system_qty, :actual_qty, :delta, keyword_init: true)

    def initialize(warehouse:, lines_params:, performed_by: nil, reason: nil)
      @warehouse    = warehouse
      @lines_params = lines_params
      @performed_by = performed_by
      @reason       = reason.presence || "Điều chỉnh tồn kho"
    end

    def call
      raise AdjustmentError, "Chưa chọn kho" if @warehouse.nil?

      parsed_lines = build_lines
      raise AdjustmentError, "Không có dòng điều chỉnh hợp lệ" if parsed_lines.empty?

      positives, negatives = split_deltas(parsed_lines)

      ActiveRecord::Base.transaction do
        stock_in_doc  = positives.any? ? build_in_document(positives)  : nil
        stock_out_doc = negatives.any? ? build_out_document(negatives) : nil

        # DUYỆT LUÔN TRONG SERVICE – chính là bước approve
        Stock::ProcessStockInService.new(stock_in_document: stock_in_doc).call  if stock_in_doc
        Stock::ProcessStockOutService.new(stock_out_document: stock_out_doc).call if stock_out_doc

        {
          stock_in_document:  stock_in_doc,
          stock_out_document: stock_out_doc,
          lines: parsed_lines
        }
      end
    end

    private

    def build_lines
      result = []

      @lines_params.each do |attrs|
        code       = attrs[:product_code].to_s.strip
        actual_str = attrs[:actual_quantity].to_s.strip
        next if code.blank? || actual_str.blank?

        product = Product.find_by(code: code)
        raise AdjustmentError, "Sản phẩm với mã #{code} không tồn tại" if product.nil?

        actual_qty = actual_str.to_f
        balance    = InventoryBalance.find_by(warehouse: @warehouse, product: product)
        system_qty = balance&.quantity.to_f
        delta      = actual_qty - system_qty

        # Không tạo dòng nếu delta = 0
        next if delta.zero?

        result << LineInput.new(
          product:     product,
          system_qty:  system_qty,
          actual_qty:  actual_qty,
          delta:       delta
        )
      end

      result
    end

    def split_deltas(lines)
      positives = []
      negatives = []

      lines.each do |line|
        if line.delta > 0
          positives << line
        elsif line.delta < 0
          negatives << line
        end
      end

      [positives, negatives]
    end

    # ------------ PHIẾU NHẬP (delta > 0) --------------
    def build_in_document(lines)
      doc = StockInDocument.create!(
        warehouse:        @warehouse,
        source_type:      "Adjustment",
        source_id:        nil,
        destination_type: "Warehouse",
        destination_id:   @warehouse.id,
        issued_on:        Date.current,
        reference_number: nil,
        notes:            "#{@reason} – điều chỉnh tăng"
      )

      lines.each do |line|
        StockInLine.create!(
          stock_in_document: doc,
          product:           line.product,
          quantity:          line.delta, # delta > 0
          # các field khác (unit_price, note, ...) nếu schema yêu cầu thì mày thêm vào đây
        )
      end

      doc
    end

    # ------------ PHIẾU XUẤT (delta < 0) --------------
    def build_out_document(lines)
      doc = StockOutDocument.create!(
        warehouse:        @warehouse,
        source_type:      "Warehouse",
        source_id:        @warehouse.id,
        destination_type: "Adjustment",
        destination_id:   nil,
        issued_on:        Date.current,
        reference_number: nil,
        notes:            "#{@reason} – điều chỉnh giảm"
      )

      lines.each do |line|
        StockOutLine.create!(
          stock_out_document: doc,
          product:            line.product,
          quantity:           line.delta.abs, # xuất kho = |delta|
        )
      end

      doc
    end
  end
end
