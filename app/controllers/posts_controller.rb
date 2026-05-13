class PostsController < ApplicationController
  before_action :require_user

  def create
    @post = current_user.posts.build(post_params) # Giả sử User has_many :posts

    respond_to do |format|
      if @post.save
        format.turbo_stream
      else
        format.html { render 'home/index', status: :unprocessable_entity }
      end
    end
  end

  private

  def post_params
    params.require(:post).permit(:name, images: [])
  end
end