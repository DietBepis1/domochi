# A task is a todo for a certain property, with the context of
# its type enum, e.g. "payment", "maintenance", etc.
class Task < ApplicationRecord
  belongs_to :property

  enum :kind, {
    maintenance: "maintenance",
    payment: "payment",
    complaint: "complaint",
    inspection: "inspection",
    utility_request: "utility_request"
  }, validate: true
end
