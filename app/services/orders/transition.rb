module Orders
  class Transition
    class Error < StandardError; end

    def self.call(order:, to:)
      new(order:, to:).call
    end

    def initialize(order:, to:)
      @order = order
      @to = to.to_s
    end

    def call
      Order.transaction do
        order.lock!
        validate_transition!

        case transition
        when :complete
          debit_account!
          order.update!(status: "successful")
        when :cancel_created
          order.update!(status: "cancelled")
        when :reverse
          reverse_account!
          order.update!(status: "cancelled")
        else
          raise Error, "Unsupported transition"
        end

        order.reload
      end
    end

    private

    attr_reader :order, :to

    def transition
      from = order.status
      return :complete if from == "created" && to == "successful"
      return :cancel_created if from == "created" && to == "cancelled"
      return :reverse if from == "successful" && to == "cancelled"

      raise Error, "Cannot transition from #{from} to #{to}"
    end

    def validate_transition!
      raise Error, "Unknown status #{to}" unless Order::STATUSES.include?(to)
    end

    def debit_account!
      account = order.user.account.lock!
      if account.balance < order.amount
        raise Error, "Insufficient balance"
      end

      AccountTransaction.create!(
        account: account,
        order: order,
        amount: order.amount,
        kind: "debit",
        reference: debit_reference
      )

      account.update!(balance: account.balance - order.amount)
    end

    def reverse_account!
      debit = AccountTransaction.find_by!(order: order, kind: "debit")

      account = order.user.account.lock!
      AccountTransaction.create!(
        account: account,
        order: order,
        amount: debit.amount,
        kind: "reversal",
        reference: reversal_reference(debit)
      )

      account.update!(balance: account.balance + debit.amount)
    end

    def debit_reference
      "order-#{order.id}-debit"
    end

    def reversal_reference(debit)
      "order-#{order.id}-reversal-#{debit.id}"
    end
  end
end
