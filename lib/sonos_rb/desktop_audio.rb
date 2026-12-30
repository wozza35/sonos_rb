require 'open3'

module SonosRB
  # Captures what a Linux desktop is playing. Adds a virtual "Sonos" output to
  # PulseAudio (or PipeWire, which speaks the same protocol) and encodes
  # whatever is sent to it as an endless MP3 stream.
  class DesktopAudio
    class Error < StandardError; end

    SINK = 'sonos_rb'
    CONTENT_TYPE = 'audio/mpeg'
    CHUNK_SIZE = 4096

    def start
      return if run('pactl', 'list', 'short', 'sinks').lines.any? { |line| line.split("\t")[1] == SINK }

      @module_id = run(
        'pactl', 'load-module', 'module-null-sink', "sink_name=#{SINK}", 'sink_properties=device.description=Sonos'
      ).strip
    end

    def stop
      run('pactl', 'unload-module', @module_id) if @module_id
      @module_id = nil
    end

    # A response body: each connection gets its own encoder, started on the
    # first read and stopped when the speaker disconnects.
    def stream
      Stream.new
    end

    class Stream
      COMMAND = [
        'ffmpeg', '-nostdin', '-loglevel', 'error',
        '-f', 'pulse', '-i', "#{SINK}.monitor",
        '-c:a', 'libmp3lame', '-b:a', '320k', '-ar', '44100', '-ac', '2',
        '-flush_packets', '1', '-f', 'mp3', 'pipe:1'
      ].freeze

      def each
        @encoder = IO.popen(COMMAND, 'rb')
        loop { yield @encoder.readpartial(CHUNK_SIZE) }
      rescue EOFError
        nil
      ensure
        close
      end

      def close
        encoder, @encoder = @encoder, nil
        return unless encoder

        Process.kill('TERM', encoder.pid)
        encoder.read # let ffmpeg finish writing, or it logs a broken pipe
      rescue Errno::ESRCH
        nil
      ensure
        encoder&.close
      end
    end

    private

    def run(*command)
      output, status = Open3.capture2e(*command)
      raise Error, "#{command.first(2).join(' ')} failed: #{output.strip}" unless status.success?

      output
    rescue Errno::ENOENT
      raise Error, "#{command.first} is not installed"
    end
  end
end
