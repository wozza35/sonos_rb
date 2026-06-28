module SonosRB
  module CLI
    module Commands
      class Base
        def self.command_name
          raise NotImplementedError
        end

        def self.help
          raise NotImplementedError
        end

        def command_name
          self.class.command_name
        end

        def help
          self.class.help
        end

        def execute
          raise NotImplementedError
        end
      end
    end
  end
end
