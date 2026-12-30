require 'ipaddr'
require 'json'
require 'rack/protection'
require 'sinatra/base'
require_relative '../desktop_audio'
require_relative '../music/library'
require_relative 'speakers'

module SonosRB
  module Web
    class App < Sinatra::Base
      MAX_TRACKS = 200
      UNREACHABLE = [SocketError, SystemCallError, Net::OpenTimeout, Net::ReadTimeout, EOFError].freeze

      set :public_folder, File.expand_path('public', __dir__)
      set :server, :puma
      set :show_exceptions, false
      set :raise_errors, false
      set :library, nil
      set :speakers, nil
      set :desktop_audio, nil
      # A live stream never finishes, so don't wait for it when shutting down.
      set :server_settings, force_shutdown_after: 1
      # Other websites must not be able to reach the API through a rebound domain.
      set :host_authorization, permitted_hosts: [
        'localhost', '.local', Socket.gethostname, IPAddr.new('0.0.0.0/0'), IPAddr.new('::/0')
      ]

      # Nor may they send it commands from the browser of someone on this network.
      use Rack::Protection::HttpOrigin

      get '/' do
        send_file File.join(settings.public_folder, 'index.html')
      end

      get '/api/features' do
        json(desktop_audio: !settings.desktop_audio.nil?)
      end

      get '/api/library' do
        json(directory: library.directory, scanning: library.scanning?, tracks: library.tracks.map(&:to_h))
      end

      post '/api/library/scan' do
        library.scan
        status 202
      end

      get '/api/speakers' do
        json(describe_speakers(settings.speakers.all))
      end

      post '/api/speakers/scan' do
        json(describe_speakers(settings.speakers.scan))
      end

      get '/api/speakers/:id/status' do
        json(player.status)
      end

      post '/api/speakers/:id/play' do
        player.play(requested_tracks, port: request.server_port)
        status 204
      end

      post '/api/speakers/:id/live' do
        fail_with 404, 'Desktop audio is not enabled.' unless settings.desktop_audio
        player.play_live(port: request.server_port)
        status 204
      end

      post '/api/speakers/:id/queue' do
        player.enqueue(requested_tracks, port: request.server_port)
        status 204
      end

      %w[resume pause next previous].each do |action|
        post "/api/speakers/:id/#{action}" do
          player.public_send(action)
          status 204
        end
      end

      post '/api/speakers/:id/seek' do
        player.seek(integer('position', 0..86_400))
        status 204
      end

      post '/api/speakers/:id/volume' do
        player.volume = integer('volume', 0..100)
        status 204
      end

      # Fetched by the speakers. send_file supports the range requests they make.
      get '/media/:id.:extension' do
        send_file track.path, type: track.content_type
      end

      # Whatever the desktop is playing is private, so only the speakers may listen.
      get Player::LIVE_PATH do
        halt 404 unless settings.desktop_audio
        halt 403 unless settings.speakers.all.any? { |speaker| speaker.host == env['REMOTE_ADDR'] }

        cache_control :no_store
        content_type DesktopAudio::CONTENT_TYPE
        settings.desktop_audio.stream
      end

      get '/art/:id' do
        artwork = track.artwork or halt 404
        cache_control :public, max_age: 86_400
        content_type artwork.content_type
        artwork.data
      end

      error Service::Error do
        fail_with 502, env['sinatra.error'].message
      end

      error(*UNREACHABLE) do
        fail_with 502, "Couldn't reach the speaker. Check it's on, then rescan."
      end

      private

      def library = settings.library

      def track
        @track ||= library.find(params['id']) || halt(404)
      end

      def player
        @player ||= settings.speakers.find(params['id']) || fail_with(404, 'Speaker not found. Try rescanning.')
      end

      def requested_tracks
        ids = body_params['track_ids']
        fail_with 422, 'No tracks given.' unless ids.is_a?(Array)

        tracks = ids.first(MAX_TRACKS).filter_map { |id| library.find(id) }
        fail_with 422, 'Those tracks are no longer in the library.' if tracks.empty?
        tracks
      end

      def integer(name, range)
        value = body_params[name]
        return value if value.is_a?(Integer) && range.cover?(value)

        fail_with 422, "#{name} must be between #{range.min} and #{range.max}."
      end

      def body_params
        @body_params ||= JSON.parse(request.body.read).then { |body| body.is_a?(Hash) ? body : {} }
      rescue JSON::ParserError
        fail_with 400, 'Invalid JSON.'
      end

      def describe_speakers(players)
        players.map { |player| { id: player.id, name: player.name, model: player.model } }
      end

      def json(data)
        content_type :json
        JSON.generate(data)
      end

      def fail_with(code, message)
        halt code, { 'Content-Type' => 'application/json' }, JSON.generate(error: message)
      end
    end
  end
end
