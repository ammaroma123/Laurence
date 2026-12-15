# Hands out running numbers (INV-0001, P-0001, W-00001) safely, even when two
# people save at the same moment.
class Counter < ApplicationRecord
  def self.next!(name)
    transaction do
      counter = lock.find_or_create_by!(name: name)
      counter.increment!(:value)
      counter.value
    end
  rescue ActiveRecord::RecordNotUnique
    retry
  end
end
