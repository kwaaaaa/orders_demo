puts "Seeding..."

users_data = [
  {
    name: "Alice",
    balance: 10_000,
    orders: [
      { amount: 1500, description: "Laptop stand", status: "created" },
      { amount: 3200, description: "Monitor", status: "created" }
    ]
  },
  {
    name: "Bob",
    balance: 5000,
    orders: [
      { amount: 800, description: "Keyboard", status: "created" },
      { amount: 1200, description: "Mouse", status: "successful" }
    ]
  },
  {
    name: "Carol",
    balance: 2500,
    orders: [
      { amount: 500, description: "USB hub", status: "successful" },
      { amount: 900, description: "Webcam", status: "cancelled" }
    ]
  }
]

users_data.each do |data|
  user = User.find_or_create_by!(name: data[:name])

  account = user.account || user.create_account!(balance: data[:balance])

  data[:orders].each do |order_data|
    order = user.orders.find_or_create_by!(
      description: order_data[:description]
    ) do |o|
      o.amount = order_data[:amount]
      o.status = "created"
    end

    next unless order.created?

    case order_data[:status]
    when "successful"
      Orders::Transition.call(order:, to: "successful")
    when "cancelled"
      Orders::Transition.call(order:, to: "cancelled")
    end
  end

  puts "  #{user.name}: balance=#{account.reload.balance}, orders=#{user.orders.count}"
end

puts "Done."
