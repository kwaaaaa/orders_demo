require "rails_helper"

RSpec.describe Orders::Transition do
  let(:user) { User.create!(name: "Test User") }
  let!(:account) { user.create_account!(balance: 10_000) }

  def create_order(amount: 1_000, status: "created")
    user.orders.create!(amount: amount, description: "Test order", status: status)
  end

  describe "created -> successful" do
    it "debits account and records transaction" do
      order = create_order(amount: 2_500)

      result = described_class.call(order:, to: "successful")

      expect(result.status).to eq("successful")
      expect(account.reload.balance).to eq(7_500)

      tx = AccountTransaction.find_by!(order: order, kind: "debit")
      expect(tx.amount).to eq(2_500)
    end

    it "raises on insufficient balance" do
      account.update!(balance: 100)
      order = create_order(amount: 500)

      expect {
        described_class.call(order:, to: "successful")
      }.to raise_error(Orders::Transition::Error, /Insufficient balance/)

      expect(order.reload.status).to eq("created")
      expect(account.reload.balance).to eq(100)
    end
  end

  describe "created -> cancelled" do
    it "cancels without touching balance" do
      order = create_order

      described_class.call(order:, to: "cancelled")

      expect(order.reload.status).to eq("cancelled")
      expect(account.reload.balance).to eq(10_000)
      expect(AccountTransaction.where(order: order)).to be_empty
    end
  end

  describe "successful -> cancelled" do
    it "reverses debit and restores balance" do
      order = create_order(amount: 3_000)
      described_class.call(order:, to: "successful")

      described_class.call(order:, to: "cancelled")

      expect(order.reload.status).to eq("cancelled")
      expect(account.reload.balance).to eq(10_000)

      expect(AccountTransaction.where(order: order, kind: "debit").count).to eq(1)
      expect(AccountTransaction.where(order: order, kind: "reversal").count).to eq(1)
    end
  end

  describe "invalid transitions" do
    it "rejects cancelled -> successful" do
      order = create_order
      described_class.call(order:, to: "cancelled")

      expect {
        described_class.call(order:, to: "successful")
      }.to raise_error(Orders::Transition::Error)
    end
  end
end
