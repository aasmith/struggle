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

# Mutation testing. Changes the code in small ways, and checks that a test fails each
# time. See README.md, and mutant.yml for the settings.

desc "Mutate what has changed since the last commit, or everything in CLASS"
task :mutate do
  if ENV["CLASS"]
    mutant "run", "--", "#{ENV["CLASS"]}*"
  else
    mutant "run", "--since", "HEAD"
  end
end

desc "Mutate everything, which takes about 15 minutes"
task "mutate:all" do
  mutant "run"
end

desc "Show every change to METHOD that no test noticed, the last time it was mutated"
task "mutate:survivors" do
  mutant "session", "subject", ENV.fetch("METHOD")
end

# Runs mutant, and shows its report without the list of tests. Every test is run for
# every mutation, so it would list all of them for each method.

def mutant(*args)
  # Bundler needs its own options, so these are added to them.
  env = { "RUBYOPT" => "#{ENV["RUBYOPT"]} -W0" }

  IO.popen(env, ["mutant", *args], err: [:child, :out]) do |report|
    report.each_line { |line| puts line unless line.start_with?("- minitest:") }
  end

  exit 1 unless $?.success?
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
