# A sample Gemfile
source "https://rubygems.org"

group :development do
  gem "rake"
  gem "hoe", ">= 3.1.0"
  gem "rdoc"
end

group :test do
  gem "test-unit"
  gem "minitest"
  gem "minitest-gcstats"
  gem "minitest-profile"
  gem "minitest-proveit"
  gem "autotest"
  gem "debride"
end

# See mutant.yml, and the rake tasks for mutation testing.
group :mutation do
  gem "mutant"
  gem "mutant-minitest"
end

group :console do
  gem "ripl"
  gem "ripl-multi_line"
end
