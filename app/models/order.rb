class Order < ApplicationRecord
  STATUSES = %w[created successful cancelled].freeze

  belongs_to :user
  has_many :account_transactions, dependent: :restrict_with_error

  validates :status, inclusion: { in: STATUSES }
  validates :amount, numericality: { greater_than: 0 }

  scope :recent, -> { order(created_at: :desc) }

  def created? = status == "created"
  def successful? = status == "successful"
  def cancelled? = status == "cancelled"
end
