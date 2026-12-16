ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  parallelize(workers: 1)
end

class ActionDispatch::IntegrationTest
  setup { @store = Store.seed_laurence! }

  def sign_in(user = nil)
    user ||= User.create!(email_address: "owner@test.qa", password: "secret123", role: "admin", name: "Ammar")
    post session_path, params: { email_address: user.email_address, password: "secret123" }
    user
  end
end
