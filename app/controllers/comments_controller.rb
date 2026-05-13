class CommentsController < ApplicationController
  before_action :require_user

  def create
    @post = Post.find(params[:comment][:post_id])
    @comment = @post.comments.build(comment_params)
    @comment.poster = current_user

    respond_to do |format|
      if @comment.save
        format.turbo_stream
      else
        # Xử lý lỗi nếu cần
      end
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:name, :post_id, :image)
  end
end