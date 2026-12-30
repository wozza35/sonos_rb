require_relative 'base'
require_relative 'av_transport/get_position_info_response'
require_relative 'av_transport/get_transport_info_response'

module SonosRB
  module Service
    class AVTransport < Base
      def set_av_transport_uri(uri, metadata: '')
        call('SetAVTransportURI', InstanceID: 0, CurrentURI: uri, CurrentURIMetaData: metadata)
      end

      def add_uri_to_queue(uri, metadata: '')
        call(
          'AddURIToQueue',
          InstanceID: 0,
          EnqueuedURI: uri,
          EnqueuedURIMetaData: metadata,
          DesiredFirstTrackNumberEnqueued: 0,
          EnqueueAsNext: 0
        )
      end

      def remove_all_tracks_from_queue
        call('RemoveAllTracksFromQueue', InstanceID: 0)
      end

      # Positions in the queue count from 1.
      def remove_track_from_queue(number)
        call('RemoveTrackFromQueue', InstanceID: 0, ObjectID: "Q:0/#{number}", UpdateID: 0)
      end

      def seek_to_track(number)
        call('Seek', InstanceID: 0, Unit: 'TRACK_NR', Target: number)
      end

      def play
        call('Play', InstanceID: 0, Speed: 1)
      end

      def pause
        call('Pause', InstanceID: 0)
      end

      def stop
        call('Stop', InstanceID: 0)
      end

      def next
        call('Next', InstanceID: 0)
      end

      def previous
        call('Previous', InstanceID: 0)
      end

      def seek(seconds)
        target = format('%d:%02d:%02d', seconds / 3600, seconds / 60 % 60, seconds % 60)
        call('Seek', InstanceID: 0, Unit: 'REL_TIME', Target: target)
      end

      def get_transport_info
        GetTransportInfoResponse.new(call('GetTransportInfo', InstanceID: 0))
      end

      def get_position_info
        GetPositionInfoResponse.new(call('GetPositionInfo', InstanceID: 0))
      end
    end
  end
end
