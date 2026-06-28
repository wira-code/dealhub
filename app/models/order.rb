class Order < ApplicationRecord
  belongs_to :user
  belongs_to :store
  has_many :order_items, dependent: :destroy
  validates :status, inclusion: { in: %w[pending paid shipped completed cancelled] }
end
