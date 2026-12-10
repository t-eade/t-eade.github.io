# frozen_string_literal: true

# A Liquid filter that stops the build with a readable message, for front matter
# that an include can't render (an unknown status:, a bad changes: entry):
#
#   {{ "Unknown status \"" | append: include.status | append: "\" in " | append: include.path | build_error }}
#
# Jekyll reports it as "Liquid Exception: <message> in <file>" and exits with an
# error, locally and in the deploy workflow.
module MathematicalJourney
  class BuildError < StandardError; end

  module BuildErrorFilter
    def build_error(message)
      raise BuildError, message.to_s
    end
  end
end

Liquid::Template.register_filter(MathematicalJourney::BuildErrorFilter)
