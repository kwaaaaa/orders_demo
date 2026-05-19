module Api
  class UsersController < ApplicationController
    include UserSerialization

    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

    def index
      users = User.includes(:account).order(:name)

      render json: users.map { |user| user_json(user) }
    end

    def show
      render json: user_detail_json(user)
    end

    private

    def user
      @user ||= User.includes(:account, :orders).find(user_params[:id])
    end

    def user_params
      params.permit(:id)
    end

    def render_not_found
      render json: { error: "User not found" }, status: :not_found
    end
  end
end
