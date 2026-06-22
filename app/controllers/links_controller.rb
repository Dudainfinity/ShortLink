class LinksController < ApplicationController
  def index
    @link = Link.new
    @links = Link.order(created_at: :desc).limit(50)
  end

  def create
    @link = Link.new(link_params)

    if @link.save
      redirect_to root_path, notice: "Link encurtado com sucesso."
    else
      @links = Link.order(created_at: :desc).limit(50)
      render :index, status: :unprocessable_content
    end
  end

  # Página de estatísticas de um link.
  def show
    @link = Link.find(params[:id])
  end

  private

  def link_params
    params.require(:link).permit(:original_url)
  end
end
