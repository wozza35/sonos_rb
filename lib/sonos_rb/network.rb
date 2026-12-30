require_relative 'ssdp/scanner'
require_relative 'device_description'

module SonosRB
  class Network
    SEARCH_TARGET = "urn:schemas-upnp-org:device:ZonePlayer:1"
    ZONE_GROUP_TOPOLOGY = "ZoneGroupTopology"

    attr_reader :zone_players

    def self.discover(**scanner_options)
      locations = SSDP::Scanner.new(SEARCH_TARGET, **scanner_options).scan
      zone_players = locations.map { |loc| DeviceDescription.new(loc).fetch }
      new(zone_players)
    end

    # Finds the household through one known speaker, for networks that block
    # multicast discovery.
    def self.from_host(host)
      zone_player = DeviceDescription.new(SSDP::Location.new("http://#{host}:1400/xml/device_description.xml")).fetch
      locations = new([zone_player]).coordinator_locations
      new(locations.map { |url| DeviceDescription.new(SSDP::Location.new(url)).fetch })
    end

    def initialize(zone_players)
      @zone_players = zone_players
    end

    def coordinator_locations
      topology.get_zone_group_state.coordinator_locations
    end

    def coordinators
      return [] if zone_players.empty?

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
