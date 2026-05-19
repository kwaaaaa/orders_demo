require "rails_helper"

RSpec.describe Orders::TransitionJob, type: :job do
  include ActiveJob::TestHelper

  let(:user) { User.create!(name: "Job User") }
  let!(:account) { user.create_account!(balance: 5_000) }
  let(:order) { user.orders.create!(amount: 1_000, description: "Job order", status: "created") }

  it "completes order when job is performed" do
    perform_enqueued_jobs only: Orders::TransitionJob do
      described_class.perform_later(order.id, "successful")
    end

    expect(order.reload.status).to eq("successful")
    expect(account.reload.balance).to eq(4_000)
  end

  it "completes order synchronously via perform_now" do
    described_class.perform_now(order.id, "successful")

    expect(order.reload.status).to eq("successful")
    expect(account.reload.balance).to eq(4_000)
  end
end
