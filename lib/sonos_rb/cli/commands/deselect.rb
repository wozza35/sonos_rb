require_relative "store_command"

module SonosRB
  module CLI
    module Commands
      class Deselect < StoreCommand
        def self.command_name
          "deselect"
        end

        def self.help
          "Return to device selection"
        end

        def execute
          store.selected_coordinator = nil
          puts "Deselected."
        end
      end
    end
  end
end
