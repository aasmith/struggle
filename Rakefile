# -*- ruby -*-

require "rubygems"
require "hoe"

Hoe.spec "struggle" do
  developer("Andrew A Smith", "andy@tinnedfruit.org")

  self.readme_file = "README.md"

  self.extra_rdoc_files = FileList['*.md']

  license ""
  # license "MIT" # this should match the license in the README
end

# Plays lots of random games, to look for moves that crash the game or leave it
# stuck. See test/test_random_play.rb for options.
task :fuzz do
  ENV["GAMES"] ||= "1000"

  ruby "-Ilib -Itest test/test_random_play.rb"
end

task :console do
  # Rather than run IRB inline, shell out. This produces a cleaner backtrace
  # that excludes rake context when an error is encountered.
  exec "irb -Ilib -rstruggle -EUTF-8"
end

task :ctags do
  sh "ctags --extra=+f -R *"
end

# vim: syntax=ruby
