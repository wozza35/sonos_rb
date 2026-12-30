require_relative "service_command"

module SonosRB
  module CLI
    module Commands
      class Volume < ServiceCommand
        def self.command_name
          "volume"
        end

        def self.help
          "Show or set the volume"
        end

        def execute
          puts "Current volume: #{service.get_volume.current_volume}"

          new_volume = prompt_for_volume
          return if new_volume.nil?

          service.set_volume(new_volume)
          puts "Volume set to #{new_volume}"
        end

        private

        def prompt_for_volume
          puts "\nSet volume (0-100, blank to keep): "
          input = gets&.strip
          return if input.nil? || input.empty?

          volume = Integer(input, exception: false)
          if volume && volume.between?(0, 100)
            volume
          else
            puts "Invalid volume."
            nil
          end
        end
      end
    end
  end
end
