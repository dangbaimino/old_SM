class StockInDocumentsController < ApplicationController
  before_action :set_document, only: [:show, :edit, :update, :destroy, :approve]
# Hang nhap tu ncc
  def index
    @documents = StockInDocument.order(reference_number: :desc).page(params[:page]).per(50)
  end

  def show; end

  def new
    @document = StockInDocument.new(status: "draft")
    @document.stock_in_lines.build
  end

  def create
    @document = StockInDocument.new(document_params)
    @document.source_type = "Bixgo"
    if @document.save
      redirect_to stock_in_documents_path, notice: "Phiếu nhập đã được tạo."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    redirect_to @document, alert: "Phiếu đã duyệt, không thể sửa." if @document.approved?
  end

  def update
    if @document.approved?
      redirect_to stock_in_documents_path, alert: "Phiếu đã duyệt, không thể sửa."
      return
    end

    if @document.update(document_params)
      redirect_to @document, notice: "Phiếu nhập đã được cập nhật."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @document.approved?
      redirect_to stock_in_documents_path, alert: "Phiếu đã duyệt, không thể xóa."
    else
      @document.destroy
      redirect_to stock_in_documents_path, notice: "Phiếu nhập đã được xóa."
    end
  end

  def approve
    begin
      Stock::ProcessStockInService.new(stock_in_document: @document).call
      redirect_to stock_in_documents_path, notice: "Phiếu nhập đã được duyệt và tồn kho đã được cập nhật."
    rescue Stock::ProcessStockInService::AlreadyApprovedError
      redirect_to @document, alert: "Phiếu đã được duyệt trước đó."
    rescue Stock::ProcessStockInService::EmptyDocumentError => e
      redirect_to @document, alert: e.message
    rescue Stock::ProcessStockInService::InsufficientStockError => e
      redirect_to stock_in_documents_path, alert: e.message
      
    rescue e
      redirect_to @document, alert: "Có lỗi khi duyệt phiếu: #{e.message}"

    end
  end

  private

  def set_document
    @document = StockInDocument.find(params[:id])
  end

  def document_params
    params.require(:stock_in_document).permit(
      :source_type,
      :note,
      stock_in_lines_attributes: [
        :id, :product_code, :quantity, :_destroy
      ]
    )
  end
end
