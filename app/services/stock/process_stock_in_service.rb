module Stock
  class ProcessStockInService
    class AlreadyApprovedError < StandardError; end
    class EmptyDocumentError < StandardError; end
    class InsufficientStockError < StandardError; end
    def initialize(stock_in_document:)
      @document = stock_in_document
    end

    def call
      raise AlreadyApprovedError, "Phiếu nhập đã duyệt" if @document.approved?
      raise EmptyDocumentError, "Phiếu nhập không có sản phẩm" if @document.stock_in_lines.empty?

      ActiveRecord::Base.transaction do

        process_inventory
       
        @document.update!(status: "approved")
      end
      @document
    end
    private
# Kiem tra kho chuyen co du hang khong
    
    def process_inventory
      @document.stock_in_lines.each do |line|
        horn_product = line.horn_product
        if !horn_product.blank? && !line.quantity.blank?
          horn_product.quantity += line.quantity
          horn_product.save
        end
      end
    end
  end
end