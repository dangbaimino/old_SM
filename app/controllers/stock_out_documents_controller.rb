class StockOutDocumentsController < ApplicationController
  before_action :set_stock_out_document, only: [:show, :edit, :update, :destroy, :approve]
  # Hang xuat cho cua hang
  # GET /stock_out_documents
  def index
      @documents = StockOutDocument.order(id: :desc).page(params[:page]).per(25) 
        
  end

  # GET /stock_out_documents/:id
  def show
  end

  # GET /stock_out_documents/new
  def new
    @document = StockOutDocument.new(  status:    :draft )
    @document.stock_out_lines.build
  end

  # GET /stock_out_documents/:id/edit
  def edit
    authorize_edit!
  end

  # POST /stock_out_documents
  def create
    @document = StockOutDocument.new(stock_out_document_params)
   

    if @document.save
      redirect_to stock_out_documents_url, notice: "Tạo phiếu xuất kho thành công."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /stock_out_documents/:id
  def update
    authorize_edit!

    if @document.update(stock_out_document_params)
      redirect_to stock_out_documents_url, notice: "Cập nhật phiếu xuất kho thành công."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /stock_out_documents/:id
  def destroy
    authorize_edit!
    @document.destroy
    redirect_to stock_out_documents_path, notice: "Đã xóa phiếu xuất kho."
  end

  # POST /stock_out_documents/:id/approve
  def approve

    begin
      Stock::ProcessStockOutService.new( stock_out_document: @document, approved_by: current_user ).call
      redirect_to stock_out_documents_url, notice: "Phiếu nhập đã được duyệt và tồn kho đã được cập nhật."
    rescue  Stock::ProcessStockOutService::AlreadyApprovedError
      redirect_to stock_out_document_url(@document), alert: "Phiếu đã được duyệt trước đó."
    rescue Stock::ProcessStockOutService::EmptyDocumentError => e
      redirect_to stock_out_document_url(@document), alert: e.message
    rescue Stock::ProcessStockOutService::InsufficientStockError => e
      redirect_to stock_out_document_url(@document), alert: e.message
    rescue e
      redirect_to stock_out_document_url(@document), alert: "Có lỗi khi duyệt phiếu: #{e.message}"

    end
  
  end

  private

  def set_stock_out_document
    @document = StockOutDocument.find(params[:id])
  end

  def stock_out_document_params
    params.require(:stock_out_document).permit(
      :number,
      :status,
      :note,
      stock_out_lines_attributes: [
        :id,
        :product_id,
        :product_code,
        :quantity,
        :unit_price,
        :amount,
        :note,
        :_destroy
      ]
    )
  end

  def authorize_edit!
    if @document.approved?
      redirect_to @document, alert: "Không thể sửa/xóa phiếu đã duyệt."
    end
  end
end
