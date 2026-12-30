require_relative 'base'

module SonosRB
  module Device
    class ZonePlayer < Base
      def room_name
        attributes[:roomName]
      end

      def display_name
        attributes[:displayName]
      end
    end
  end
end
