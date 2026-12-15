Store.seed_laurence!

# Creates the first owner login. Change the password right after first sign-in.
email = ENV.fetch("OWNER_EMAIL", "owner@laurence.local")
User.find_or_create_by!(email_address: email) do |u|
  u.name = "Owner"
  u.role = "owner"
  u.password = ENV.fetch("OWNER_PASSWORD") { SecureRandom.base58(12).tap { |p| puts "Owner password: #{p}" } }
end
