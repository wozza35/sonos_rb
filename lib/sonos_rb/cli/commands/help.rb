require_relative "store_command"

module SonosRB
  module CLI
    module Commands
      class Help < StoreCommand
        def self.command_name
          "help"
        end

        def self.help
          "Show available commands"
        end

        def execute
          CommandRegistry.commands_for(store).each { |cmd| puts "  #{cmd.command_name} - #{cmd.help}" }
        end
      end
    end
  end
end
