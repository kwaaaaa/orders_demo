class AddCheckConstraints < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :accounts,
                         "balance >= 0",
                         name: "accounts_balance_non_negative"

    add_check_constraint :orders,
                         "status IN ('created', 'successful', 'cancelled')",
                         name: "orders_status_valid"

    add_check_constraint :orders,
                         "amount > 0",
                         name: "orders_amount_positive"

    add_check_constraint :account_transactions,
                         "kind IN ('debit', 'reversal')",
                         name: "account_transactions_kind_valid"

    add_check_constraint :account_transactions,
                         "amount > 0",
                         name: "account_transactions_amount_positive"
  end
end
