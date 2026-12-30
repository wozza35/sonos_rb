require 'digest'
require 'wahwah'

module SonosRB
  module Music
    # An audio file on disk, described by its tags (or its filename without them).
    class Track
      CONTENT_TYPES = {
        '.mp3' => 'audio/mpeg',
        '.m4a' => 'audio/mp4',
        '.flac' => 'audio/flac',
        '.wav' => 'audio/wav',
        '.ogg' => 'audio/ogg',
        '.wma' => 'audio/x-ms-wma',
      }.freeze
      COVER_FILES = %w[cover folder front].product(%w[jpg jpeg png]).map { |parts| parts.join('.') }.freeze
      Artwork = Data.define(:data, :content_type)

      attr_reader :id, :path, :title, :artist, :album, :number, :disc, :duration

      # The id is derived from the path so that URLs already in a Sonos queue
      # keep working after a restart.
      def initialize(path)
        @path = path
        @id = Digest::SHA256.hexdigest(path)[0, 16]
        read_tags
      end

      def filename
        File.basename(path)
      end

      def extension
        File.extname(path).downcase
      end

      def content_type
        CONTENT_TYPES.fetch(extension)
      end

      def artwork
        embedded_artwork || folder_artwork
      end

      def to_h
        { id:, title:, artist:, album:, number:, disc:, duration:, filename: }
      end

      private

      def read_tags
        tag = parse_tags
        @title = text(tag&.title) || File.basename(path, '.*')
        @artist = text(tag&.artist) || 'Unknown artist'
        @album = text(tag&.album) || File.basename(File.dirname(path))
        @number = tag&.track.to_i
        @disc = tag&.disc.to_i
        @duration = tag&.duration&.round
      end

      # A file with damaged tags may still play, so it is kept in the library.
      def parse_tags
        WahWah.open(path)
      rescue StandardError
        nil
      end

      def text(value)
        value = value.to_s.encode('UTF-8', invalid: :replace, undef: :replace).scrub.delete("\u0000").strip
        value unless value.empty?
      end

      def embedded_artwork
        image = parse_tags&.images&.first
        Artwork.new(data: image[:data], content_type: image[:mime_type]) if image && image[:data]
      end

      def folder_artwork
        cover = Dir.children(File.dirname(path)).find { |name| COVER_FILES.include?(name.downcase) }
        return unless cover

        content_type = cover.downcase.end_with?('png') ? 'image/png' : 'image/jpeg'
        Artwork.new(data: File.binread(File.join(File.dirname(path), cover)), content_type:)
      end
    end
  end
end
