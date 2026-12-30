require_relative 'base'
require_relative 'rendering_control/get_volume_response'

module SonosRB
  module Service
    class RenderingControl < Base
      DEFAULT_CHANNEL = 'Master'

      def get_volume(channel: DEFAULT_CHANNEL)
        GetVolumeResponse.new(call('GetVolume', InstanceID: 0, Channel: channel))
      end

      def set_volume(volume, channel: DEFAULT_CHANNEL)
        call('SetVolume', InstanceID: 0, Channel: channel, DesiredVolume: volume)
      end
    end
  end
end
