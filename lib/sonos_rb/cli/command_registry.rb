require_relative "commands/scan"
require_relative "commands/select"
require_relative "commands/volume"
require_relative "commands/deselect"
require_relative "commands/help"
require_relative "commands/exit"

module SonosRB
  module CLI
    # Builds the commands offered in the current context. A selected device
    # reports its capabilities as service objects; this boundary pairs each
    # service with the command that drives it, and hands the command its service.
    module CommandRegistry
      SERVICE_COMMANDS = {
        "RenderingControl" => Commands::Volume,
      }.freeze

      def self.commands_for(store)
        if (coordinator = store.selected_coordinator)
          service_commands(coordinator) + [Commands::Deselect.new(store)] + base_commands(store)
        else
          [Commands::Scan.new(store), Commands::Select.new(store)] + base_commands(store)
        end
      end

      def self.service_commands(coordinator)
        coordinator.all_services.filter_map do |service|
          command_class = SERVICE_COMMANDS[service.name]
          command_class.new(service) if command_class
        end
      end

      def self.base_commands(store)
        [Commands::Help.new(store), Commands::Exit.new(store)]
      end
    end
  end
end
