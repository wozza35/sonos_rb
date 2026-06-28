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

      def coordinator_udns
        service('ZoneGroupTopology').get_zone_group_state.coordinator_udns
      end
    end
  end
end
