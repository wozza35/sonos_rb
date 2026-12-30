require_relative 'track'

module SonosRB
  module Music
    # The audio files below a directory. Scanning happens in the background, as
    # reading the tags of a large collection takes a while.
    class Library
      attr_reader :directory

      def initialize(directory)
        @directory = File.expand_path(directory)
        @tracks = {}
        @lock = Mutex.new
      end

      def scan
        @lock.synchronize do
          return if scanning?

          @thread = Thread.new { @tracks = read_tracks }
        end
      end

      def scanning?
        @thread&.alive? || false
      end

      def tracks
        @tracks.values
      end

      def find(id)
        @tracks[id]
      end

      private

      def read_tracks
        paths = Dir.glob('**/*', base: directory)
                   .select { |path| Track::CONTENT_TYPES.key?(File.extname(path).downcase) }
                   .map { |path| File.join(directory, path) }
                   .select { |path| File.file?(path) && File.readable?(path) }

        paths.map { |path| Track.new(path) }
             .sort_by { |track| [track.album.downcase, track.disc, track.number, track.path] }
             .to_h { |track| [track.id, track] }
      end
    end
  end
end
