require_relative 'soap/envelope'

module SonosRB
  # Describes a track to a speaker as DIDL-Lite, the UPnP metadata format.
  class TrackMetadata
    def initialize(track, base_url:)
      @track = track
      @base_url = base_url
    end

    def uri
      "#{base_url}/media/#{track.id}#{track.extension}"
    end

    def to_xml
      <<~XML.delete("\n")
        <DIDL-Lite xmlns="urn:schemas-upnp-org:metadata-1-0/DIDL-Lite/" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:upnp="urn:schemas-upnp-org:metadata-1-0/upnp/">
        <item id="-1" parentID="-1" restricted="true">
        <res protocolInfo="http-get:*:#{track.content_type}:*"#{duration}>#{escape(uri)}</res>
        <dc:title>#{escape(track.title)}</dc:title>
        <dc:creator>#{escape(track.artist)}</dc:creator>
        <upnp:album>#{escape(track.album)}</upnp:album>
        <upnp:albumArtURI>#{escape("#{base_url}/art/#{track.id}")}</upnp:albumArtURI>
        <upnp:class>object.item.audioItem.musicTrack</upnp:class>
        </item>
        </DIDL-Lite>
      XML
    end

    private

    attr_reader :track, :base_url

    # Without this the speaker reports no length, so the track can't be seeked.
    def duration
      seconds = track.duration
      format(' duration="%d:%02d:%02d"', seconds / 3600, seconds / 60 % 60, seconds % 60) if seconds
    end

    def escape(value) = SOAP::Envelope.escape(value)
  end
end
