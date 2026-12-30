require 'socket'
require_relative 'service'
require_relative 'track_metadata'

module SonosRB
  # Plays music on a coordinator, using its queue so that tracks follow on.
  class Player
    LIVE_PATH = '/live.mp3'
    LIVE_TITLE = 'Desktop audio'
    MAX_QUEUE_ITEMS = 500

    LIVE_METADATA = <<~XML.delete("\n")
      <DIDL-Lite xmlns="urn:schemas-upnp-org:metadata-1-0/DIDL-Lite/" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:upnp="urn:schemas-upnp-org:metadata-1-0/upnp/">
      <item id="R:0/0/0" parentID="R:0/0" restricted="true">
      <dc:title>#{LIVE_TITLE}</dc:title>
      <upnp:class>object.item.audioItem.audioBroadcast</upnp:class>
      <desc id="cdudn" nameSpace="urn:schemas-rinconnetworks-com:metadata-1-0/">SA_RINCON65031_</desc>
      </item>
      </DIDL-Lite>
    XML

    def initialize(zone_player)
      @zone_player = zone_player
      @lock = Mutex.new
      @plays = 0
    end

    def host = transport.host

    def id
      zone_player.udn.delete_prefix('uuid:')
    end

    def name
      zone_player.room_name
    end

    def model
      zone_player.display_name || zone_player.model_name
    end

    # Replaces the queue. Playback starts as soon as the first track is queued,
    # because queueing takes one request per track. Another call to play abandons
    # whatever is still to be queued.
    def play(tracks, port:)
      current = @plays += 1
      @lock.synchronize do
        first, *rest = tracks
        transport.remove_all_tracks_from_queue
        add_to_queue(first, port)
        select_queue
        transport.play
        rest.each do |track|
          break unless current == @plays

          add_to_queue(track, port)
        end
      end
    end

    def queue
      response = content_directory.browse_queue(limit: MAX_QUEUE_ITEMS)
      items = response.items.map { |item| item.to_h.except(:uri).merge(track_id: track_id(item.uri)) }
      { total: response.total, items: }
    end

    # Queue positions count from 1.
    def play_from_queue(position)
      @lock.synchronize do
        select_queue
        transport.seek_to_track(position)
        transport.play
      end
    end

    def remove_from_queue(position) = transport.remove_track_from_queue(position)
    def clear_queue = transport.remove_all_tracks_from_queue

    def enqueue(tracks, port:)
      @lock.synchronize { tracks.each { |track| add_to_queue(track, port) } }
    end

    # Plays the desktop audio stream. The x-rincon-mp3radio scheme makes the
    # speaker treat it as an endless radio station rather than a file.
    def play_live(port:)
      @lock.synchronize do
        uri = "x-rincon-mp3radio://#{local_address}:#{port}#{LIVE_PATH}"
        transport.set_av_transport_uri(uri, metadata: LIVE_METADATA)
        transport.play
      end
    end

    # Live streams can't be paused, only stopped.
    def pause
      transport.get_position_info.track_uri&.end_with?(LIVE_PATH) ? transport.stop : transport.pause
    end

    def resume = transport.play
    def next = transport.next
    def previous = transport.previous
    def seek(seconds) = transport.seek(seconds)

    def volume=(level)
      rendering_control.set_volume(level)
    end

    def status
      position = transport.get_position_info
      live = position.track_uri&.end_with?(LIVE_PATH) || false
      {
        live:,
        state: transport.get_transport_info.state,
        volume: rendering_control.get_volume.current_volume,
        title: live ? LIVE_TITLE : position.title,
        artist: position.artist,
        album: position.album,
        track_id: track_id(position.track_uri),
        queue_position: position.track_number,
        position: position.position,
        duration: position.duration,
      }
    end

    private

    attr_reader :zone_player

    def select_queue
      transport.set_av_transport_uri("x-rincon-queue:#{id}#0")
    end

    # The library's id for one of our own URLs
    def track_id(uri) = uri&.[](%r{/media/(\h{16})\.}, 1)

    def add_to_queue(track, port)
      metadata = TrackMetadata.new(track, base_url: "http://#{local_address}:#{port}")
      transport.add_uri_to_queue(metadata.uri, metadata: metadata.to_xml)
    end

    # The address of this machine as seen by the speaker, which fetches the
    # audio from us. Connecting a UDP socket picks a route but sends nothing.
    def local_address
      UDPSocket.open do |socket|
        socket.connect(transport.host, 1400)
        socket.addr.last
      end
    end

    def transport
      @transport ||= service('AVTransport')
    end

    def content_directory
      @content_directory ||= service('ContentDirectory')
    end

    def rendering_control
      @rendering_control ||= service('RenderingControl')
    end

    def service(name)
      zone_player.all_services.find { |service| service.name == name }
    end
  end
end
