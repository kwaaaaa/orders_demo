module Api
  class OrdersController < ApplicationController
    include UserSerialization

    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
    rescue_from Orders::Transition::Error, with: :render_transition_error

    def transition
      Orders::TransitionJob.perform_now(order.id, to_status)

      render json: user_detail_json(reloaded_user)
    end

    private

    def order
      @order ||= Order.find(order_params[:id])
    end

    def reloaded_user
      User.includes(:account, :orders).find(order.user_id)
    end

    def order_params
      params.permit(:id, :to)
    end

    def to_status
      order_params.fetch(:to)
    end

    def render_transition_error(error)
      render json: { error: error.message }, status: :unprocessable_entity
    end

    def render_not_found
      render json: { error: "Record not found" }, status: :not_found
    end
  end
end
