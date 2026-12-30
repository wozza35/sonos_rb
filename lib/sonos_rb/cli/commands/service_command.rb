require_relative "base"

module SonosRB
  module CLI
    module Commands
      # A command that drives a single service on the selected device.
      class ServiceCommand < Base
        def initialize(service)
          @service = service
        end

        private

        attr_reader :service
      end
    end
  end
end
