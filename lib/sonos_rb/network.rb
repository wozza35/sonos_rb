require_relative 'ssdp/scanner'
require_relative 'device_description'

module SonosRB
  class Network
    SEARCH_TARGET = "urn:schemas-upnp-org:device:ZonePlayer:1"
    ZONE_GROUP_TOPOLOGY = "ZoneGroupTopology"

    attr_reader :zone_players

    def self.discover
      locations = SSDP::Scanner.new(SEARCH_TARGET).scan
      zone_players = locations.map { |loc| DeviceDescription.new(loc).fetch }
      new(zone_players)
    end

    def initialize(zone_players)
      @zone_players = zone_players
    end

    def coordinators
      zone_players.select do |zone_player|
        coordinator_udns.include?(zone_player.udn)
      end
    end

    private

    def coordinator_udns
      @coordinator_udns ||= topology.get_zone_group_state.coordinator_udns
    end

    def topology
      zone_players.first.all_services.find { |service| service.name == ZONE_GROUP_TOPOLOGY }
    end
  end
end
