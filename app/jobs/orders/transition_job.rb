module Orders
  class TransitionJob < ApplicationJob
    queue_as :default

    def perform(order_id, to_status)
      order = Order.find(order_id)
      Transition.call(order:, to: to_status)
    rescue Transition::Error => e
      Rails.logger.error("[Orders::TransitionJob] order=#{order_id} #{e.message}")
      raise
    end
  end
end
