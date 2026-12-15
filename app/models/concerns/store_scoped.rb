# Every shop's records stay apart: queries only see the store you are working in,
# and new records are filed under it. Use .all_stores to look across all of them.
module StoreScoped
  extend ActiveSupport::Concern

  included do
    belongs_to :store
    default_scope { Current.store ? where(store_id: Current.store.id) : all }
    before_validation { self.store_id ||= Current.store&.id }
  end

  class_methods do
    def all_stores = unscope(where: :store_id)
  end
end
