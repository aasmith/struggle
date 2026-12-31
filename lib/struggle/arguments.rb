module Arguments
  def fancy_accessor(*args)
    @__args ||= []
    @__args.push(*args)

    attr_accessor(*args)
  end

  # Lists the arguments of the class, including any it has inherited.
  def arguments
    inherited_arguments | (@__args || [])
  end

  private

  def inherited_arguments
    superclass ? superclass.arguments : []
  end
end

class Object
  include Arguments
end
