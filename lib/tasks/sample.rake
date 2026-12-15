namespace :sample do
  desc "Add 50 sample customers, 50 watches and 10 jewelry pieces to the first shop"
  task load: :environment do
    puts SampleData.load!
  end

  desc "Remove all sample data and give its codes back"
  task clear: :environment do
    puts SampleData.clear!
  end
end
