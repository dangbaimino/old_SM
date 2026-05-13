module Stock
  class ProcessStockOutService
    class AlreadyApprovedError < StandardError; end
    class EmptyDocumentError < StandardError; end
    class InsufficientStockError < StandardError; end

    def initialize(stock_out_document:, approved_by:)
      @document    = stock_out_document
      @approved_by = approved_by
    end

    def call
      raise AlreadyApprovedError, "Phiếu đã được duyệt" if @document.approved?
      raise EmptyDocumentError,    "Phiếu không có dòng sản phẩm" if @document.stock_out_lines.empty?

      ActiveRecord::Base.transaction do
        process_inventory
        @document.update!(
          status:      "approved",
          
        )


       

        
      end

      @document
    end

    private

    def process_inventory
      @document.stock_out_lines.each do |line|
        horn_product = line.horn_product
        if !horn_product.blank? && !line.quantity.blank?
          if line.quantity > horn_product.quantity
            horn_product.quantity = 0
          else
            horn_product.quantity -= line.quantity
          end
          horn_product.save
        end
      end
    end
    
  end
end



