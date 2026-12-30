require_relative '../base'

module SonosRB
  module Service
    class AVTransport < Base
      class GetTransportInfoResponse
        def initialize(response)
          @response = response
        end

        # One of PLAYING, PAUSED_PLAYBACK, STOPPED or TRANSITIONING
        def state
          @response.elements['//CurrentTransportState'].text
        end
      end
    end
  end
end
