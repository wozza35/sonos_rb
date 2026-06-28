require_relative "base"

module SonosRB
  module CLI
    module Commands
      # A command that operates on the session (discovery, selection, navigation).
      class StoreCommand < Base
        def initialize(store)
          @store = store
        end

        private

        attr_reader :store
      end
    end
  end
end
