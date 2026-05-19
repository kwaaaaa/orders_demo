require "rails_helper"

RSpec.describe "Api::Orders", type: :request do
  let(:user) { User.create!(name: "API User") }
  let!(:account) { user.create_account!(balance: 5_000) }
  let(:order) { user.orders.create!(amount: 1_000, description: "API order", status: "created") }

  describe "POST /api/orders/:id/transition" do
    it "returns updated user in response body" do
      post "/api/orders/#{order.id}/transition", params: { to: "successful" }, as: :json

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["balance"]).to eq(4_000.0)
      expect(body["orders"].find { |o| o["id"] == order.id }["status"]).to eq("successful")
    end

    it "returns error on insufficient balance" do
      account.update!(balance: 100)

      post "/api/orders/#{order.id}/transition", params: { to: "successful" }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.parsed_body["error"]).to match(/Insufficient balance/)
    end
  end
end
