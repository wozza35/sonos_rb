require_relative "store_command"

module SonosRB
  module CLI
    module Commands
      class Exit < StoreCommand
        def self.command_name
          "exit"
        end

        def self.help
          "Exit the CLI"
        end

        def execute
          exit(0)
        end
      end
    end
  end
end
