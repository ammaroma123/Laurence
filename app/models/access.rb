# Who may do what. Every page and button goes through this one table.
#
#   admin       the main login: everything, and the only one who makes logins and changes settings
#   owner       everything in every shop, except logins and settings
#   staff       a shop employee: sells in one shop, never sees cost, profit or another shop
#   accountant  the money side with costs, in one shop or all; cannot sell or change stock
module Access
  ROLES = {
    "admin"      => %i[view sell payments customers floor money costs stores manage admin],
    "owner"      => %i[view sell payments customers floor money costs stores manage],
    "staff"      => %i[view sell payments customers floor],
    "accountant" => %i[view payments money costs stores]
  }.freeze

  ROLE_NAMES = { "admin" => "Main admin", "owner" => "Owner", "staff" => "Sales", "accountant" => "Accountant" }.freeze
  ROLE_NOTES = {
    "admin" => "Everything in every shop. Makes logins and changes settings.",
    "owner" => "Everything in every shop, with costs and profit. No logins or settings.",
    "staff" => "Sells in one shop. Never sees cost, profit, reports or another shop.",
    "accountant" => "Sales, payments, returns, expenses, reports and costs. Cannot sell or change stock."
  }.freeze

  # controller => { action => permission }; :* covers the actions not named.
  RULES = {
    "home" => { "*": :view }, "sessions" => { "*": :view }, "passwords" => { "*": :view }, "display_currencies" => { "*": :view },
    "sales" => { index: :view, show: :view, invoice: :view, new: :sell, create: :sell, item_row: :sell, "*": :manage },
    "payments" => { confirm: :money, reopen: :money, "*": :payments },
    "items" => { index: :view, show: :view, lookup: :view, "*": :manage },
    "item_costs" => { "*": :manage },
    "customers" => { index: :view, show: :view, lookup: :view, destroy: :manage, "*": :customers },
    "count_sheets" => { owner_check: :manage, "*": :floor }, "movements" => { "*": :floor }, "tray_cards" => { "*": :floor },
    "purchases" => { index: :money, show: :money, "*": :manage },
    "suppliers" => { "*": :money }, "expenses" => { "*": :money }, "expense_categories" => { "*": :money }, "reports" => { "*": :money },
    "sale_returns" => { index: :money, show: :money, "*": :manage },
    "branches" => { index: :stores, show: :stores, create: :admin, "*": :manage },
    "holders" => { show: :stores, "*": :manage },
    "stores" => { switch: :view, index: :manage, "*": :admin },
    "users" => { "*": :admin }, "settings" => { "*": :admin }, "code_series" => { "*": :admin }
  }.freeze

  def self.permission_for(controller, action)
    rules = RULES[controller.to_s] or return :view
    rules[action.to_sym] || rules[:*] || :admin
  end

  def self.allows?(role, permission) = ROLES.fetch(role.to_s, []).include?(permission)
end
