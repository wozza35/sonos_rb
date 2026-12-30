require_relative '../network'
require_relative '../player'

module SonosRB
  module Web
    # Remembers the discovered players, as discovery takes several seconds.
    class Speakers
      def initialize(port:, host: nil)
        @port = port
        @host = host
        @lock = Mutex.new
      end

      def all
        @lock.synchronize { @players ||= discover }
      end

      def scan
        @lock.synchronize { @players = discover }
      end

      def find(id)
        all.find { |player| player.id == id }
      end

      private

      def discover
        network = @host ? Network.from_host(@host) : Network.discover(port: @port)
        network.coordinators
               .select { |zone_player| zone_player.all_services.any? { |service| service.name == 'AVTransport' } }
               .map { |zone_player| Player.new(zone_player) }
               .uniq(&:id)
               .sort_by { |player| player.name.to_s }
      end
    end
  end
end
