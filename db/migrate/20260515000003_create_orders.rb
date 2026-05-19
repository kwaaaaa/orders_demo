class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "created"
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.text :description

      t.timestamps
    end

    add_index :orders, :status
  end
end
