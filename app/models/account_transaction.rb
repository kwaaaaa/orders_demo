class AccountTransaction < ApplicationRecord
  KINDS = %w[debit reversal].freeze

  belongs_to :account
  belongs_to :order

  validates :kind, inclusion: { in: KINDS }
  validates :amount, numericality: { greater_than: 0 }
  validates :reference, presence: true, uniqueness: true
end
