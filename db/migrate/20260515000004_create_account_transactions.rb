class CreateAccountTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :account_transactions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :kind, null: false
      t.string :reference, null: false

      t.timestamps
    end

    add_index :account_transactions, :reference, unique: true
    add_index :account_transactions, %i[order_id kind], unique: true
  end
end
