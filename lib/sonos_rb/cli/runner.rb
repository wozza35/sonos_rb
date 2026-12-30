require_relative "command_registry"
require_relative "session"
require "readline"

module SonosRB
  module CLI
    class Runner
      HINT = "Type 'help' for a list of commands, 'exit' to quit."
      UNKNOWN_COMMAND = "Unknown command: '%s'. #{HINT}"

      def initialize(store = Session.new)
        @store = store
      end

      def start
        puts "SonosRB CLI started"
        print_menu
        previous = @store.selected_coordinator

        while (line = Readline.readline(prompt, true)) do
          run_command(line)

          if @store.selected_coordinator != previous
            print_menu
            previous = @store.selected_coordinator
          end
        end
      end

      private

      def prompt
        coordinator = @store.selected_coordinator
        coordinator ? "#{coordinator.room_name}> " : "> "
      end

      def print_menu
        CommandRegistry.commands_for(@store).each do |cmd|
          puts "  #{cmd.command_name} - #{cmd.help}"
        end
      end

      def run_command(name)
        command = CommandRegistry.commands_for(@store).find { |cmd| cmd.command_name == name }
        if command
          command.execute
        else
          puts UNKNOWN_COMMAND % name
        end
      end
    end
  end
end
