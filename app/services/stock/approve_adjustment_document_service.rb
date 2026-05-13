module Stock
  class ApproveAdjustmentDocumentService
    def initialize(document:, approved_by:)
      @doc = document
      @approved_by = approved_by
    end

    def call
      raise "Phiếu đã duyệt" if @doc.approved?
      raise "Không có dòng hợp lệ" if @doc.adjustment_document_lines.empty?

      positives = @doc.adjustment_document_lines.select { |l| l.delta_quantity.to_f > 0 }
      negatives = @doc.adjustment_document_lines.select { |l| l.delta_quantity.to_f < 0 }

      ActiveRecord::Base.transaction do
        stock_in  = positives.any? ? build_stock_in(positives)  : nil
        stock_out = negatives.any? ? build_stock_out(negatives) : nil

        Stock::ProcessStockInService.new(stock_in_document: stock_in).call if stock_in
        Stock::ProcessStockOutService.new(stock_out_document: stock_out, approved_by: @approved_by).call if stock_out
       
        @doc.update!(
          status:            "approved",
          approved_by:       @approved_by,
          approved_at:       Time.current,
          stock_in_document: stock_in,
          stock_out_document: stock_out
        )
      end
    end

    private

    def build_stock_in(lines)
      doc = StockInDocument.new(
        warehouse:        @doc.warehouse,
        status:           "draft",
        source_type:      "AdjustmentDocument",
        source_id:        @doc.id,
        
      )

      lines.each do |line|
        doc.stock_in_lines.build(
          product:  line.product,
          quantity: line.delta_quantity
        )
      end

      doc.save!
      doc
    end

    def build_stock_out(lines)
      doc = StockOutDocument.new(
        warehouse:        @doc.warehouse,
        status:           "draft",
        destination_type: "AdjustmentDocument",
        destination_id:   @doc.id,
        created_by:       @approved_by
      )

      lines.each do |line|
        doc.stock_out_lines.build(
          product:  line.product,
          quantity: line.delta_quantity.abs
        )
      end

      doc.save!   # Validate sẽ PASS vì stock_out_lines đã build trước
      doc
    end
  end
end
