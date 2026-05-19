module Api
  module UserSerialization
    extend ActiveSupport::Concern

    private

    def user_json(user)
      {
        id: user.id,
        name: user.name,
        balance: user.account&.balance&.to_f || 0.0
      }
    end

    def user_detail_json(user)
      user_json(user).merge(
        orders: user.orders.recent.map { |order| order_json(order) }
      )
    end

    def order_json(order)
      {
        id: order.id,
        status: order.status,
        amount: order.amount.to_f,
        description: order.description,
        created_at: order.created_at,
        allowed_transitions: allowed_transitions(order)
      }
    end

    def allowed_transitions(order)
      case order.status
      when "created"
        %w[successful cancelled]
      when "successful"
        %w[cancelled]
      else
        []
      end
    end
  end
end
