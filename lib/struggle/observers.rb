
# A simple wrapper around all observers. Encapsulates the discovery of
# different types of (active) observers.

class Observers
  def initialize(observers)
    @observers = observers.select(&:active?)
  end
end

