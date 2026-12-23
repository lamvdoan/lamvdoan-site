class BlogsController < ApplicationController
  include TitleConcern

  layout "blog"

  before_action :set_blog, only: [:show, :edit, :update, :destroy]
  before_action :set_blog_list_params, only: [:index, :show]
  before_action :set_title_on_header, except: [:update, :create, :destroy, :show]

  access all: [:show, :index], admin: :all

  # GET /blogs
  def index
    query = params[:q]
    @query = query.strip.presence if query.is_a?(String)
    @topics = Topic.has_blogs
    @selected_topic = @topics.find { |topic| topic.id.to_s == params[:topic_id] }

    blogs = @query ? Blog.matching_title(@query) : Blog.all
    blogs = blogs.where(topic_id: @selected_topic.id) if @selected_topic
    @blogs = blogs.order(created_at: :desc).page(params[:page])
    @title = title_delimiter("Blog")
  end

  # GET /blogs/1
  def show
    @title = title_delimiter(@blog.title)
    @title_on_header = @blog.title
  end

  # GET /blogs/new
  def new
    @blog = Blog.new
  end

  # GET /blogs/1/edit
  def edit
  end

  # POST /blogs
  def create
    @blog = Blog.new(blog_params)

    respond_to do |format|
      if @blog.save
        format.html { redirect_to @blog, notice: 'Blog was successfully created.' }
      else
        render :new
      end
    end
  end

  # PATCH/PUT /blogs/1
  def update
    if @blog.update(blog_params)
      redirect_to @blog, notice: 'Blog was successfully updated.'
    else
      render :edit
    end
  end

  # DELETE /blogs/1
  def destroy
    @blog.destroy
    redirect_to blogs_url, notice: 'Blog was successfully destroyed.'
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_blog
      @blog = Blog.friendly.find(params[:id])
    end

    def blog_params
      params.require(:blog).permit(:title, :body, :topic_id, :description)
    end

    def set_blog_list_params
      @blog_list_params = request.query_parameters.slice("q", "topic_id", "page").select do |_key, value|
        value.is_a?(String) && value.present?
      end
    end

    def set_title_on_header
      @title_on_header = "Blog"
    end
end
